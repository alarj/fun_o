import hashlib
import tempfile
import unittest
from pathlib import Path
from unittest.mock import AsyncMock, patch

import httpx
from fastapi import HTTPException

from app.main import (
    _build_gpx_bytes,
    _gpx_route_length_m,
    _inject_exact_checkpoint_points,
    _parse_gpx_bytes,
    _route_gpx_with_brouter,
    _stored_gpx_response,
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

    def test_download_uses_stored_filename(self) -> None:
        content = b"<gpx/>"
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "opaque.gpx"
            path.write_bytes(content)
            with patch("app.main._gpx_storage_path", return_value=path):
                response = _stored_gpx_response({
                    "display_name": "Raja kuvatav nimi",
                    "download_filename": "Pärdi rada.gpx",
                    "storage_rel_path": "381/opaque.gpx",
                    "file_sha256": hashlib.sha256(content).hexdigest(),
                })

        self.assertEqual(response.path, path)
        self.assertEqual(response.headers["content-disposition"], "attachment; filename*=utf-8''P%C3%A4rdi%20rada.gpx")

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
