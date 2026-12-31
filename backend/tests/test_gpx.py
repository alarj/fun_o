from collections import OrderedDict
import hashlib
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from threading import Event
from unittest.mock import AsyncMock, patch

import httpx
from fastapi import HTTPException
from fastapi.responses import FileResponse

from app.main import (
    _build_gpx_bytes,
    _gpx_route_length_m,
    _inject_exact_checkpoint_points,
    _parse_gpx_bytes,
    _route_gpx_with_brouter,
    _stored_gpx_response,
    competitor_download_gpx_track,
)


class GpxHelpersTest(unittest.TestCase):
    def setUp(self) -> None:
        self.checkpoints = [
            {"checkpoint_id": 10, "title": "Algus Ä", "latitude": 59.0, "longitude": 24.0},
            {"checkpoint_id": 20, "title": "Vahe Ö", "latitude": 59.001, "longitude": 24.002},
            {"checkpoint_id": 30, "title": "Lõpp Ü", "latitude": 59.002, "longitude": 24.004},
        ]

    def test_gpx_round_trip_preserves_track_and_waypoints(self) -> None:
        points = [(59.0, 24.0), (59.001, 24.002), (59.002, 24.004)]
        content = _build_gpx_bytes("Test õ", self.checkpoints, points)

        parsed_points, waypoints = _parse_gpx_bytes(content)

        self.assertEqual(points, parsed_points)
        self.assertEqual([10, 20, 30], [item["checkpoint_id"] for item in waypoints])
        self.assertEqual("Vahe Ö", waypoints[1]["title"])
        self.assertGreater(_gpx_route_length_m(parsed_points), 0)

    def test_exact_checkpoint_coordinates_are_injected_in_order(self) -> None:
        routed = [
            (59.00001, 24.00001),
            (59.0005, 24.001),
            (59.00101, 24.00201),
            (59.0015, 24.003),
            (59.00201, 24.00401),
        ]

        result = _inject_exact_checkpoint_points(routed, self.checkpoints)

        exact = [(item["latitude"], item["longitude"]) for item in self.checkpoints]
        indices = [result.index(point) for point in exact]
        self.assertEqual(indices, sorted(indices))


class GpxDownloadCacheTest(unittest.TestCase):
    def setUp(self) -> None:
        self.directory = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.enterContext(patch("app.main.gpx_file_cache", OrderedDict()))
        self.enterContext(patch("app.main.gpx_file_cache_bytes", 0))
        self.enterContext(patch("app.main.settings.gpx_storage_dir", str(self.directory)))

    def store(self, track_id: int, filename: str, content: bytes) -> dict:
        (self.directory / filename).write_bytes(content)
        return {
            "gpx_track_id": track_id,
            "download_filename": "Pärdi rada.gpx",
            "storage_rel_path": filename,
            "file_sha256": hashlib.sha256(content).hexdigest(),
        }

    def test_download_uses_verified_bytes_without_reopening_storage(self) -> None:
        meta = self.store(1, "opaque.gpx", b"<gpx/>")
        response = _stored_gpx_response(meta)
        self.assertEqual(response.body, b"<gpx/>")
        self.assertEqual(response.headers["content-disposition"], "attachment; filename*=utf-8''P%C3%A4rdi%20rada.gpx")
        with patch("app.main._gpx_storage_path", side_effect=AssertionError("cache hit touched storage")):
            self.assertEqual(_stored_gpx_response(meta).body, b"<gpx/>")

    def test_cache_hit_can_finish_while_another_file_is_loading(self) -> None:
        cached = self.store(1, "cached.gpx", b"cached")
        slow = self.store(2, "slow.gpx", b"slow")
        _stored_gpx_response(cached)
        read_started = Event()
        release_read = Event()
        open_file = Path.open

        def open_with_delay(path: Path, *args, **kwargs):
            if path.name == "slow.gpx":
                read_started.set()
                if not release_read.wait(timeout=5):
                    raise AssertionError("slow GPX read was not released")
            return open_file(path, *args, **kwargs)

        with patch.object(Path, "open", open_with_delay), ThreadPoolExecutor(max_workers=2) as pool:
            slow_response = pool.submit(_stored_gpx_response, slow)
            try:
                self.assertTrue(read_started.wait(timeout=2))
                cached_response = pool.submit(_stored_gpx_response, cached)
                self.assertEqual(cached_response.result(timeout=2).body, b"cached")
            finally:
                release_read.set()
            self.assertEqual(slow_response.result(timeout=2).body, b"slow")

    def test_hit_does_not_extend_expiry(self) -> None:
        meta = self.store(1, "opaque.gpx", b"<gpx/>")
        with patch("app.main.GPX_CACHE_TTL_SECONDS", 10), patch("app.main.monotonic", return_value=0) as clock:
            _stored_gpx_response(meta)
            (self.directory / "opaque.gpx").unlink()
            clock.return_value = 9
            self.assertEqual(_stored_gpx_response(meta).body, b"<gpx/>")
            clock.return_value = 10
            with self.assertRaises(HTTPException) as error:
                _stored_gpx_response(meta)
            self.assertEqual(error.exception.status_code, 404)

    def test_new_version_is_loaded_before_old_version_expires(self) -> None:
        old = self.store(1, "old.gpx", b"old")
        new = self.store(1, "new.gpx", b"new")
        self.assertEqual(_stored_gpx_response(old).body, b"old")
        self.assertEqual(_stored_gpx_response(new).body, b"new")

    def test_byte_limit_evicts_least_recently_used_and_skips_oversized_files(self) -> None:
        first = self.store(1, "first.gpx", b"abc")
        second = self.store(2, "second.gpx", b"def")
        third = self.store(3, "third.gpx", b"ghi")
        large = self.store(4, "large.gpx", b"oversized")
        with patch("app.main.GPX_CACHE_MAX_BYTES", 6):
            _stored_gpx_response(first)
            _stored_gpx_response(second)
            _stored_gpx_response(first)
            _stored_gpx_response(third)
            self.assertIsInstance(_stored_gpx_response(large), FileResponse)
            with patch("app.main._gpx_storage_path", wraps=lambda path: self.directory / path) as resolve_path:
                _stored_gpx_response(first)
                _stored_gpx_response(third)
                resolve_path.assert_not_called()
                _stored_gpx_response(second)
                resolve_path.assert_called_once_with("second.gpx")

    def test_hash_mismatch_does_not_fill_cache(self) -> None:
        meta = self.store(1, "opaque.gpx", b"valid")
        (self.directory / "opaque.gpx").write_bytes(b"corrupt")
        with self.assertRaises(HTTPException) as error:
            _stored_gpx_response(meta)
        self.assertEqual(error.exception.status_code, 409)
        (self.directory / "opaque.gpx").write_bytes(b"valid")
        self.assertEqual(_stored_gpx_response(meta).body, b"valid")


class GpxDownloadAuthorizationTest(unittest.IsolatedAsyncioTestCase):
    async def test_revoked_permission_blocks_cached_download(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            content = b"<gpx/>"
            (Path(directory) / "route.gpx").write_bytes(content)
            meta = {
                "gpx_track_id": 1,
                "download_filename": "route.gpx",
                "storage_rel_path": "route.gpx",
                "file_sha256": hashlib.sha256(content).hexdigest(),
            }
            with (
                patch("app.main.settings.gpx_storage_dir", directory),
                patch("app.main.gpx_file_cache", OrderedDict()),
                patch("app.main.gpx_file_cache_bytes", 0),
                patch("app.main._resolve_user_id", return_value=42),
                patch("app.main._get_from_ords", new_callable=AsyncMock) as get_meta,
            ):
                get_meta.side_effect = [meta, {}]
                response = await competitor_download_gpx_track(1, None)
                self.assertEqual(response.body, content)
                with self.assertRaises(HTTPException) as error:
                    await competitor_download_gpx_track(1, None)
                self.assertEqual(error.exception.status_code, 404)
                self.assertEqual(get_meta.await_count, 2)


class GpxRouterTest(unittest.IsolatedAsyncioTestCase):
    async def test_watchdog_is_retried_and_route_is_returned(self) -> None:
        watchdog = httpx.Response(400, text="operation killed by thread-priority-watchdog after 0 seconds")
        route = httpx.Response(200, json={"features": [{"geometry": {"coordinates": [[24, 59], [25, 60]]}}]})
        client = AsyncMock()
        client.get.side_effect = [watchdog, route]
        with patch("app.main.httpx.AsyncClient") as factory, patch("app.main.asyncio.sleep", new_callable=AsyncMock) as sleep:
            factory.return_value.__aenter__.return_value = client
            result = await _route_gpx_with_brouter([{"latitude": 59, "longitude": 24}, {"latitude": 60, "longitude": 25}])
        self.assertEqual(result, [(59, 24), (60, 25)])
        self.assertEqual(client.get.await_count, 2)
        sleep.assert_awaited_once()

    async def test_invalid_waypoint_is_reported_without_retry(self) -> None:
        client = AsyncMock()
        client.get.return_value = httpx.Response(400, text="start not found")
        with patch("app.main.httpx.AsyncClient") as factory:
            factory.return_value.__aenter__.return_value = client
            with self.assertRaises(HTTPException) as error:
                await _route_gpx_with_brouter([{"latitude": 59, "longitude": 24}, {"latitude": 60, "longitude": 25}])
        self.assertEqual(error.exception.detail["details"], {"router_status": 400, "router_error": "start not found"})
        client.get.assert_awaited_once()


if __name__ == "__main__":
    unittest.main()
