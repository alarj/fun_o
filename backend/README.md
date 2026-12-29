# FastAPI <-> ORDS integration notes

FastAPI expects these ORDS endpoints under `{ORDS_BASE_URL}`:
- POST `/auth/google/upsert` - loob/uuendab Google kasutaja kirje ja tagastab `user_id`.
- POST `/auth/dev/resolve-user` (dev-only login helper) - leiab või loob dev-kasutaja (`user_id`/`email`) testlogini jaoks.
- GET `/auth/has-role?user_id=...&role_code=...` - kontrollib, kas kasutajal on nõutud roll (nt superadmin).
- GET `/auth/user-profile?user_id=...` - tagastab kasutaja profiiliandmed (`email`, `full_name`, `auth_type`, `google_sub`) sessiooni rikastamiseks ja admin refresh-session valideerimiseks.
- POST `/competitions/register` - registreerib kasutaja võistlusele osalejana ligipääsukoodi alusel.
- POST `/organizers/register` - registreerib kasutaja võistluse korraldajaks korraldaja koodi alusel.
- POST `/submissions` - salvestab vastuse või küsimuseta checkpointi sündmuse, hindab selle ja tagastab punktitulemuse koos competitor popupi jaoks vajalike lisaväljadega (õiged vastused, koguaeg, hetke koht ja tingimuslikult kumulatiivne linnulennuline vahemaa).
- GET `/competitor/join-config` - tagastab competitor liitumisvoo anti-bot konfiguratsiooni (reCAPTCHA võtmed/flags).
- POST `/competitor/join-preview` - valideerib liitumiskoodi ja tagastab liitumise eelvaate (võistlus + tingimused).
- POST `/competitor/join-complete` - lõpetab liitumise, seob kasutaja osalusega ja salvestab tingimuste nõustumise.
- GET `/competitor/competitions?user_id=...` - toob kasutaja aktiivsed/sobivad osalusega võistlused.
- GET `/competitor/open-checkpoints?competition_id=...&user_id=...` - tagastab küsimuste avamiseks lubatud KP-d; FastAPI võib need kokku panna lokaalsest static payload + participant-state cache'ist.
- GET `/competitor/map-checkpoints?competition_id=...&user_id=...` - tagastab kaardivaate KP andmed (asukohad, staatused, answered lipud ja asukohanõudega KP-de efektiivse vastamisraadiuse).
- GET `/competitor/competition-content?competition_id=...` - tagastab jagatava competitor static payload'i (KP-de staatiline sisu + küsimuste tekstid/valikud, ilma participant-state'ita).
- GET `/competitor/checkpoint-state?competition_id=...&user_id=...` - tagastab ühe participanti answered checkpoint id-de seisu.
- GET `/competitor/progress?competition_id=...&user_id=...` - tagastab osaleja progressi kokkuvõtte (KP-de arv, vastatud, skoor).
- GET `/competitor/my-submissions?competition_id=...&user_id=...` - toob osaleja enda vastuste loendi.
- GET `/competitor/my-submission-detail?competition_id=...&submission_id=...&lang_code=...&user_id=...` - toob osaleja ühe vastuse detailvaate.
- GET `/competitor/session-by-participant?user_id=...&competition_participant_id=...` - valideerib osalus-sessiooni ja tagastab aktiivse osaluse andmed.
- GET `/competitor/terms?competition_id=...&user_id=...&lang_code=...` - tagastab võistluse osalustingimused valitud keeles.
- GET `/results/score?competition_id=...&user_id=...` - tagastab kasutaja skoori võistluses.
- GET `/organizer/leaderboard?competition_id=...` - tagastab korraldaja leaderboardi (punktid, tempo, distants jms).
- GET `/organizer/checkpoint-results?competition_id=...` - tagastab KP-põhise koondstatistika korraldajale.
- GET `/organizer/checkpoint-responders?competition_id=...&checkpoint_id=...` - tagastab konkreetsele KP-le vastanud osalejad.
- GET `/organizer/participant-submissions?competition_id=...&user_id=...` - tagastab valitud osaleja vastuste ajajoone + koondnäitajad.
- GET `/organizer/submission-detail?competition_id=...&user_id=...&submission_id=...` - tagastab korraldajale ühe vastuse detaili.
- GET `/i18n/translations?lang=...&default_lang=...` - tagastab UI tõlked valitud keele jaoks.
- GET `/admin/competitions?user_id=...` - tagastab admini hallatavate võistluste loendi.
- GET `/admin/onboarding-options` - tagastab, kas uuele adminile võib pakkuda tühja uue võistluse loomist.
- GET `/admin/competition-overview?competition_id=...` - tagastab valitud võistluse admin ülevaateandmed.
- GET `/admin/questions-overview?competition_id=...` - tagastab küsimuste/KP-de ülevaate admin halduses.
- GET `/admin/checkpoints?competition_id=...` - tagastab valitud võistluse KP-de loendi.
- GET `/admin/competitions/map-layers?competition_id=...` - tagastab võistlusele lubatud kaardikihtide sidumise.
- GET `/admin/competitions/overlay?competition_id=...` - tagastab võistluse aktiivse oma kaardi metadata, kui see on olemas.
- GET `/admin/competitions/overlays/pending-processing` - tagastab aktiivsed oma kaardid, mille töötlus tuleb käivitada või taastada.
- GET `/admin/competitions/route?competition_id=...` - tagastab salvestatud raja pikkuse snapshoti koos staatuse, algoritmi, hashi ja KP järjekorraga.
- GET `/admin/competitions/terms?competition_id=...&lang_code=...` - tagastab adminile tingimuste teksti redigeerimiseks.
- POST `/admin/checkpoints` - loob uue kontrollpunkti.
- POST `/admin/checkpoints/update` - uuendab kontrollpunkti andmeid.
- POST `/admin/checkpoints/delete` - teeb kontrollpunkti soft-delete; kui KP-l on aktiivne küsimus, lõpetatakse see enne automaatselt soft-delete'iga.
- POST `/admin/questions` - loob uue küsimuse kontrollpunkti alla.
- POST `/admin/questions/update` - uuendab küsimust ja seotud valikuid/vastuseid.
- POST `/admin/questions/delete` - teeb küsimuse soft-delete.
- POST `/admin/question-options` - lisab valikvastuse küsimusele.
- POST `/admin/question-answers` - lisab tekstvastuse/õige vastuse reegli küsimusele.
- POST `/admin/access-codes` - loob või uuendab ligipääsukoodi.
- POST `/admin/competitions/create-empty` - loob adminile uue tühja võistluse ja lisab ta kohe korraldajaks.
- POST `/admin/competitions/copy` - kopeerib admini hallatava võistluse ning lisab kopeerija uuele võistlusele korraldajaks.
- POST `/admin/competitions/map-layers` - salvestab võistluse aktiivsed kaardikihid.
- POST `/admin/competitions/overlay` - salvestab või asendab võistluse aktiivse oma kaardi metadata.
- POST `/admin/competitions/overlay/meta` - uuendab olemasoleva oma kaardi nime ja attributioni ilma faili ega tile-state'i muutmata.
- POST `/admin/competitions/overlay/processing` - uuendab oma kaardi töötluse staatust ja tile metadata't.
- POST `/admin/competitions/overlay/delete` - teeb võistluse oma kaardi soft-delete.
- POST `/admin/competitions/dates` - uuendab võistluse algus/lõpp kuupäevi.
- POST `/admin/competitions/meta` - uuendab võistluse metaandmeid (nimi, tüüp, staatus, location lipud jne).
- POST `/admin/competitions/route/request` - märgib võistluse raja pikkuse taustaarvutuseks ootel olevaks.
- POST `/admin/competitions/route/calculate-now` - arvutab valitud võistluse raja pikkuse kohe välja ja tagastab snapshoti.
- POST `/admin/competitions/routes/process-pending` - käivitab ootel raja-arvutuste batch-protsessi käsitsi.
- POST `/admin/competitions/terms` - salvestab võistluse tingimuste teksti.
- GET `/superadmin/competitions` - tagastab kõik võistlused superadmin vaates.
- GET `/superadmin/translations` - tagastab tõlgete halduse andmed (filtrid + kirjed).
- POST `/superadmin/competitions` - loob uue võistluse superadmini kaudu.
- POST `/superadmin/competitions/copy` - kopeerib olemasoleva võistluse seadistused/sisu.
- POST `/superadmin/organizers/remove` - eemaldab kasutaja korraldaja rollist valitud võistlusel.
- POST `/superadmin/translations/upsert` - lisab/uuendab tõlkekirje.
- POST `/superadmin/translations/delete` - teeb tõlkekirje soft-delete.

Expected ORDS JSON responses:
- `auth/google/upsert` -> `{ "user_id": 123 }`
- `auth/dev/resolve-user` -> `{ "user_id": 123 }`
- `auth/has-role` -> `{ "has_role":"Y|N" }`
- `auth/user-profile` -> `{ "email":"...", "full_name":"...", "auth_type":"GOOGLE|ANON|...", "google_sub":"..." }`
- `competitions/register` -> `{ "competition_id": 456 }`
- `organizers/register` -> `{ "competition_id": 456 }`
- `submissions` -> `{ "submission_id": 789, "is_correct": "Y|N", "awarded_points": 0, "total_score": 42, "correct_answer_texts": ["..."], "other_correct_answer_texts": ["..."], "total_elapsed_seconds": 2975, "total_distance_m": 2460, "distance_display_allowed": "Y|N", "current_rank": 2 }`
  - request `question_id` on kohustuslik ainult `QUESTION` interactioni jaoks; `CHECK_ONLY` puhul võib selle ära jätta.
  - eduka `CHECK_ONLY` submiti korral tagastab teenus `awarded_points = 1`.
  - request may include `lang_code`; backend forwards it to ORDS so localized correct-answer texts can be returned for `SINGLE_CHOICE` questions.
  - `correct_answer_texts` contains every correct answer shown to the competitor after submit.
  - `other_correct_answer_texts` contains the remaining correct answers when the competitor answered correctly and more than one correct answer exists.
  - `total_elapsed_seconds` is the competitor total elapsed time on that competition from the first submission until the just-saved submission.
  - `current_rank` is the competitor rank immediately after the just-saved submission using the same ordering rule as results/leaderboard.
  - `distance_display_allowed = Y` only when the just-saved submission row itself contains `submissions.latitude` and `submissions.longitude` and the competition distance logic has at least two usable geo points; otherwise competitor UI must not show the distance line for that popup.
  - when `distance_display_allowed = Y`, `total_distance_m` is the cumulative as-the-crow-flies distance using the same DB-side calculation as organizer results.
- `competitor/join-preview` -> `{ "competition_id": 1, "competition_name":"...", "already_active_for_user":"Y|N", "terms": {...}, "join_proof":"..." }`
  - FastAPI kontrollib enne ORDS kutset competitor join anti-bot reeglit:
    - vaikimisi reCAPTCHA v3 token (`recaptcha_v3_token`);
    - madala skoori korral tagastab FastAPI vea `JOIN_CAPTCHA_V2_REQUIRED`, mille järel frontend kordab sama preview kutset reCAPTCHA v2 tokeniga (`recaptcha_v2_token`);
    - ORDS-i ei kutsuta enne, kui FastAPI on captcha kontrolli aktsepteerinud või anti-bot kaitse on konfiguratsioonis välja lülitatud.
    - kui `APP_ENV=production` ja reCAPTCHA võtmed on ainult osaliselt seadistatud, katkestab FastAPI voo veaga `JOIN_CAPTCHA_UNAVAILABLE` (fail-closed), mitte ei lülita kaitset vaikselt välja.
  - `join_proof` on FastAPI signeeritud lühiajaline proof, mis seob preview tulemuse sama koodi, aliase, tingimuste versiooni ja anonüümse competitor sessiooniga.
  - Join-preview katse logitakse alati struktureeritud `INFO` rea kujul sündmusega `competitor_join_preview`; logi sisaldab tulemust (`ok|error`), tehnilist veakoodi, ajakulu, captcha rada (`v3|v2|none`) ja maskeeritud sisendi digesteid.
- `competitor/join-config` -> `{ "enabled": true|false, "v3_site_key":"...", "v2_site_key":"...", "v3_action":"competitor_join_preview" }`
- `competitor/join-complete` -> `{ "user_id":123, "competition_participant_id":456, "competition_id":1, "switched_from_participant_id":null, "no_change":"Y|N" }`
  - Request peab alati sisaldama `join_proof` välja, mille FastAPI valideerib enne ORDS `join-complete` kutset ka siis, kui anti-bot kaitse on konfiguratsioonis välja lülitatud.
  - Join-complete katse logitakse alati struktureeritud `INFO` rea kujul sündmusega `competitor_join_complete`; edulogi sisaldab loodud/seotud `competition_participant_id` väärtust ja vealogi sisaldab `status_code` + `error_code` välja.
- `competitor/competitions` -> `{ "items": [{ "competition_id": 1, "name": "...", "type": "R|S" }] }`
- `competitor/open-checkpoints` -> `{ "items": [...], "status":"ACTIVE|...", "starts_at":"...", "ends_at":"..." }`
  - iga checkpoint võib sisaldada välja `checkpoint_interaction` väärtustega `QUESTION`, `CHECK_ONLY`, `MASS_START`.
- `competitor/map-checkpoints` -> `{ "items": [...], "status":"ACTIVE|...", "starts_at":"...", "ends_at":"...", "mass_start_at":"...", "show_competitor_location":"Y|N" }`
  - asukohanõudega KP (`location_required = Y`) `radius_m` on efektiivne vastamisraadius:
    - `checkpoints.radius_m`, kui see on määratud;
    - muidu `competitions.radius_m`;
    - kui kumbki puudub, tagastatakse `0`.
  - payload võib lisaks sisaldada `competition_type`, `status`, `starts_at`, `ends_at`, `current_source_hash`, `mass_start_at`, `show_competitor_location` ja `route`.
  - `route` väljastatakse ainult siis, kui salvestatud raja snapshoti `calculated_source_hash` klapib jooksva `current_source_hash` väärtusega.
- `competitor/competition-content` -> `{ "items": [...], "competition_type":"R|S", "status":"ACTIVE|...", "starts_at":"...", "ends_at":"...", "use_location":"Y|N", "show_competitor_location":"Y|N", "mass_start_at":"...", "current_source_hash":"...", "route":{...} }`
  - payload sisaldab competitor-flow jaoks vajalikku staatilist checkpoint/question sisu:
    - checkpoint metadata
    - küsimuse tekstid
    - `SINGLE_CHOICE` valikud
    - efektiivne `radius_m`
    - võistluse kaardikäitumise lipp `show_competitor_location`
  - payload ei sisalda participant-specific `is_answered` välju.
- `competitor/checkpoint-state` -> `{ "items": [{"checkpoint_id":123}, ...] }`
  - payload sisaldab ainult participanti answered checkpoint id-de loendit.
  - oluline: see vastus ei sisalda `is_answered` välja; answered-seis tuleb tuletada ainult `checkpoint_id` olemasolu järgi.
  - seda payloadi ei tohi parsida sama helperiga, mis loeb `map-checkpoints` või `open-checkpoints` vahepayloadist `is_answered = 'Y'` lippe, sest vastasel juhul lähevad `START` / `FINISH` reeglid valeks.
- `competitor/progress` -> `{ "total_checkpoints": 10, "answered_checkpoints": 3, "score": 30 }`
- `competitor/my-submissions` -> `{ "items": [...] }`
  - ajajoon võib sisaldada nii `submission_source = SUBMISSION` kui `submission_source = EVENT` ridu.
  - iga item võib sisaldada välja `leg_distance_m`, mis tähendab linnulennulist lõiku eelmisest ajaliselt läbitud checkpointist sellesse checkpointi.
  - esimese ajaliselt läbitud checkpointi `leg_distance_m` väärtus on `0`.
- `competitor/my-submission-detail` -> `{ ... }`
- `competitor/session-by-participant` -> `{ "participant": {...} }`
  - participant may include `competition_type` (`R|S`) in addition to name/description/location flags.
  - location competitions may also include a ready/current `route` snapshot so competitor landing view can show route length without a separate ORDS call.
- `competitor/terms` -> `{ "competition_id":1, "terms": {...} }`
- `results/score` -> `{ "score": 42 }`
- `organizer/leaderboard` -> `{ "access_granted":"Y|N", "items":[...] }`
- `organizer/checkpoint-results` -> `{ "access_granted":"Y|N", "items":[...] }`
- `organizer/checkpoint-responders` -> `{ "access_granted":"Y|N", "items":[...] }`
- `organizer/participant-submissions` -> `{ "access_granted":"Y|N", "items":[...], "total_elapsed_seconds":1234, "total_distance_m":2460, "distance_available":"Y|N" }`
  - ajajoon võib sisaldada nii `submission_source = SUBMISSION` kui `submission_source = EVENT` ridu.
- `organizer/submission-detail` -> `{ "access_granted":"Y|N", ... }`
- `i18n/translations` -> `{ "lang":"et","default_lang":"et","items":{"competitor.heading":"..."}}`
- `admin/competitions` -> `{ "items": [...] }`
- `admin/onboarding-options` -> `{ "can_create_empty_competition": true|false }`
- `admin/competition-overview` -> `{ ..., "type": "R|S", "mass_start_at":"...", "route": { ... } }`
- `admin/competitions/route` -> `{ "competition_id":..., "calc_status":"PENDING|PROCESSING|READY|FAILED", "route_length_m":..., "algorithm_code":"...", "included_checkpoint_count":..., "route_order_json":[...], "calculated_source_hash":"...", "requested_at":"...", "started_at":"...", "calculated_at":"...", "calculation_duration_ms":..., "attempt_count":..., "error_message":"..." }`
  - route payload may also contain `current_source_hash` and `is_current` for admin UI state rendering.
- `admin/questions-overview` -> `{ "items": [...] }`
  - iga checkpointi reas võib olla `checkpoint_interaction`.
  - admin KP nimekirjas kuvatakse küsimusega seotud tegevusnupp ainult siis, kui `checkpoint_interaction = QUESTION`.
  - kui `checkpoint_interaction = QUESTION` ja checkpointil on aktiivne küsimus, kuvatakse tegevusena küsimuse muutmine; kui aktiivset küsimust ei ole, kuvatakse tegevusena uue küsimuse loomine.
- `admin/checkpoints` -> `{ "items": [...] }`
- `admin/competitions/map-layers` -> `{ "items": [{"layer_code":"..."}] }`
- `admin/competitions/overlay` (GET) -> `{ "overlay_id":..., "display_name":"...", "attribution":"&copy; ...", "processing_status":"UPLOADED|PROCESSING|READY|FAILED", "tile_min_zoom":..., "tile_max_zoom":..., "crs_code":"EPSG:3301", "bounds_3301":{...}, "width_px":..., "height_px":... }` või tühi objekt, kui aktiivne oma kaart puudub.
- `admin/competitions/overlay` (GET) tagastab overlay metadata admin UI jaoks; kui `processing_status != READY`, ei tohi frontend pakkuda seda kasutatava kaardina admin kaardivaadetes.
- Overlay upload valideerib world file põhjal arvutatud boundse Eesti L-EST97 mõistlikkuse vastu; kui `bounds_3301` jääb väljapoole X `300000..800000` või Y `6300000..7000000`, lükatakse upload tagasi.
- `admin/competitions/terms` -> `{ "competition_id":1, "terms": {...} }`
- `admin/checkpoints` -> `{ "checkpoint_id": 123 }`
- `admin/questions` -> `{ "question_id": 456 }`
- `admin/question-options` -> `{ "option_id": 789 }`
- `admin/question-answers` -> `{ "answer_id": 321 }`
- `admin/access-codes` -> `{ "access_code_id": 654, "code": "123456" }`
- `admin/competitions/create-empty` -> `{ "competition_id":..., "organizer_code":"..." }`
- `admin/competitions/copy` -> `{ "competition_id":..., "organizer_code":"..." }`
- `admin/competitions/overlay` (POST) -> `{ "overlay_id":..., "display_name":"...", "attribution":"&copy; ...", "processing_status":"UPLOADED|PROCESSING|READY|FAILED", "crs_code":"EPSG:3301", "bounds_3301":{...}, "width_px":..., "height_px":... }`
- `admin/competitions/overlay/meta` -> `{ "ok": true }` või tühi 200 JSON
- `admin/competitions/overlay/processing` -> `{ "ok": true }` või tühi 200 JSON
- `admin/competitions/overlay/delete` -> `{ "ok": true }` või tühi 200 JSON
- `admin/*/update|delete|dates|meta|map-layers|terms` -> `{ "ok": true }` or empty 200 JSON

Admin participant-map-layer rule:
- `map_layers.json` participant-default values must not be treated as already-saved participant map selections for a competition.
- If `competitions.use_location = 'Y'` and competition status is `ACTIVE`, then at least one active row must exist in `competition_participant_map_layers`.
- This rule is enforced in two places:
  - when saving participant map-layer selection for an already active location competition;
  - when saving competition meta that would result in `status = ACTIVE` together with `use_location = 'Y'`.
- `superadmin/competitions` -> `{ "items": [...] }` (GET) or `{ "competition_id":..., "organizer_code":"..." }` (POST/copy)
- `superadmin/translations` -> `{ "items": [...] }`
- `superadmin/organizers/remove` -> `{ "ok": true }` or empty 200 JSON
- `superadmin/translations/upsert|delete` -> `{ "ok": true }` or empty 200 JSON

Session cookie flow:
- `POST /api/auth/google` now sets two HttpOnly admin cookies:
  - `SESSION_COOKIE_NAME` (short-lived access cookie, default `funo_session`)
  - `SESSION_REFRESH_COOKIE_NAME` (longer-lived refresh cookie, default `funo_session_refresh`)
- When the access cookie has expired but refresh cookie is still valid, backend restores the admin session without forcing a fresh Google login.
- Refresh restore validates the user only when the short-lived access cookie has expired, so ORDS load does not grow to one check per request.
- Refresh-cookie taastamine kontrollib ka `token_kind = refresh`, et access-tokenit ei saaks kasutada refresh-cookie asemel.
- `GET /api/auth/session` is the lightweight admin bootstrap/session endpoint for frontend reload flow: it restores `user_id`, `email` and `full_name` from current session context so admin UI can decide the first visible state without showing placeholder user text.
- Kui refresh-cookie taastamise ajal tekib ORDS-i 5xx / unreachable tüüpi ajutine tõrge, backend ei kustuta admin küpsiseid; kaitstud admin API vastab sellisel juhul 503-ga, mitte ei sunni kasutajat kohe uuesti Google kaudu autentima.
- If a protected admin/superadmin request later hits ORDS/DB with a deleted or soft-deleted admin user, backend treats that as session/auth failure (`401`) instead of surfacing a business error. Frontend returns the user to Google re-auth instead of showing a red technical error.
- Anonymous competitor join/session flows are not changed by this rule; the re-auth handling is limited to admin/superadmin Google-session paths.
- `POST /api/dev/login` sets competitor session cookie (`COMPETITOR_SESSION_COOKIE_NAME`, default `funo_competitor_session`) in dev mode (`APP_ENV=dev`).
- `POST /api/competitor/join-complete` sets both competitor cookies:
  - `COMPETITOR_SESSION_COOKIE_NAME` (signed session payload incl. user/participant)
  - `COMPETITOR_PARTICIPATION_COOKIE_NAME` (active participant id token)
- `GET /api/competitor/session` validates competitor cookies against ORDS (`competitor/session-by-participant`) and refreshes cookie TTL.
- Bundled mobile app note:
  - competitor API requests must be sent with credentials enabled from the WebView/client;
  - backend must allow the bundled app origin via CORS;
  - competitor cookies must use a cross-site compatible SameSite policy when the app calls API from `localhost` / `capacitor://localhost` origin.
- `POST /api/auth/logout` clears both admin cookies (`SESSION_COOKIE_NAME`, `SESSION_REFRESH_COOKIE_NAME`).
- Protected admin/superadmin endpoints resolve user from `SESSION_COOKIE_NAME`; competitor endpoints resolve user from competitor cookies.
- `user_id` in payload and `x-user-id` header are optional guards; if sent, they must match session user.

Required backend env:
- `ORDS_BASE_URL`
- `SESSION_SECRET` (required for cookie signing)
- Optional: `SESSION_COOKIE_NAME`, `SESSION_REFRESH_COOKIE_NAME`, `SESSION_ACCESS_TTL_MINUTES`, `SESSION_REFRESH_TTL_DAYS`, `COMPETITOR_SESSION_COOKIE_NAME`, `COMPETITOR_PARTICIPATION_COOKIE_NAME`, `COMPETITOR_PARTICIPATION_COOKIE_TTL_HOURS`, `SESSION_COOKIE_SECURE`, `COMPETITOR_COOKIE_SAMESITE`, `CORS_ALLOWED_ORIGINS`, `ORDS_USERNAME`, `ORDS_PASSWORD`, `GOOGLE_CLIENT_ID`, `APP_ENV`, `LOG_LEVEL`
- Optional bundled-app prompt config: `FUNO_ANDROID_APP_DOWNLOAD_URL`
- Optional admin onboarding / anti-spam config: `ADD_EMPTY_COMPETITION_TO_NEW_ADMIN`, `MAX_NEW_COMPETITIONS`, `MAX_COMPETITION_ADMIN`
- Optional overlay config: `OVERLAY_STORAGE_DIR`, `OVERLAY_MAX_UPLOAD_BYTES`, `OVERLAY_MAX_DIMENSION_PX`, `OVERLAY_TILE_MIN_ZOOM`, `OVERLAY_TILE_MAX_ZOOM`
- Optional overlay config: `OVERLAY_STORAGE_DIR`, `OVERLAY_MAX_UPLOAD_BYTES`, `OVERLAY_MAX_DIMENSION_PX`, `OVERLAY_TILE_MIN_ZOOM`, `OVERLAY_TILE_MAX_ZOOM`, `OVERLAY_TILE_TOKEN_TTL_SECONDS`
- `MAX_COMPETITION_ADMIN` kehtib ainult kasutajatele, kellel puudub aktiivne `SYSTEM_OWNER` roll.
- Admini limiidi arvestusse lähevad ainult need võistlused, kus kasutajal on aktiivne korraldaja-seos ja võistlus ise ei ole soft-delete'itud.
- `ADD_EMPTY_COMPETITION_TO_NEW_ADMIN` + `MAX_NEW_COMPETITIONS` juhivad ainult uue admini onboarding'u valikus kuvatavat "loo tühi võistlus" pakkumist.
- Kui adminil ei ole ühtegi aktiivset korraldaja-võistlust, näitab admin frontend eraldi onboarding-kaarti:
  - pealkiri kasutab sisselogitud kasutaja `full_name` väärtust, kui see on sessioonist olemas;
  - "Mis on fun-o?" avatakse adminis modalis, mitte eraldi brauseritab'is;
  - sama intro link on olemas nii sisselogimise kaardil kui ka võistluseta admini onboarding-vaates;
  - enne esimese vaate otsust ei näidata tühja admin UI-d, vaid blokeerivat laadimisvaadet tekstiga "Laen andmeid...".
- Admini ORDS vood, mis loovad korraldaja-seose (`organizers/register`, admin create/copy with organizer add), aktsepteerivad ainult aktiivset Google-auth kasutajat; `ANON` või kustutatud kasutaja ID ei läbi enam kontrolli.
- Overlay upload voog salvestab source-failid `OVERLAY_STORAGE_DIR` alla ning käivitab taustatöö, mis lõikab rasteri tile'ideks ja uuendab staatust `UPLOADED -> PROCESSING -> READY|FAILED`.
- Backend startup proovib uuesti käivitada aktiivsed overlay'd, mille staatus on jäänud `UPLOADED` või `PROCESSING`.
- Võistluse kopeerimisel saab overlay kirje kaasa võtta ilma serveri kettal olevaid faile dubleerimata: uus `competition_map_overlays` rida viitab samale `storage_rel_path` / `tile_storage_rel_path` väärtusele.
- Optional magnetic declination config: `DECLINATION_SERVICE_URL_TEMPLATE`, `DECLINATION_REFRESH_DAYS`
- Optional map-provider keys: `MAPYCZ_API_KEY`, `MAPTILER_API_KEY`, `MML_API_KEY`
- Optional i18n config: `LANG_AVAILABLE` (for example `et,en`), `LANG_DEFAULT` (for example `et`)
- Bundled competitor app recommended backend config:
  - `CORS_ALLOWED_ORIGINS=http://localhost,https://localhost,capacitor://localhost`
  - `COMPETITOR_COOKIE_SAMESITE=none`
  - `SESSION_COOKIE_SECURE=true`
- Bundled competitor app external-service allowlist notes:
  - Google reCAPTCHA web keys used by competitor join must allow `localhost` in their allowed domains, otherwise bundled app join-preview fails before ORDS.
  - Mapy.cz API keys used by `mapycz_outdoor` must allow bundled WebView referrers such as `localhost` (and in practice `127.0.0.1` may also be needed), otherwise tiles return provider-side invalid API key errors only in bundled app mode.
- Bundled competitor web-entry prompt note:
  - `/api/competitor/mobile-app-config` is a lightweight FastAPI-only endpoint; it does not call ORDS.
  - `FUNO_ANDROID_APP_DOWNLOAD_URL` lets the competitor web page show a sideload download link for the bundled Android app.
  - current browser-to-app handoff uses Android custom scheme `funo://open`.
- Optional competitor join anti-bot config:
  - `RECAPTCHA_JOIN_V3_SITE_KEY`
  - `RECAPTCHA_JOIN_V3_SECRET_KEY`
  - `RECAPTCHA_JOIN_V2_SITE_KEY`
  - `RECAPTCHA_JOIN_V2_SECRET_KEY`
  - `RECAPTCHA_JOIN_V3_ACTION` (default `competitor_join_preview`)
  - `RECAPTCHA_JOIN_V3_SCORE_THRESHOLD` (default `0.4`)
  - `RECAPTCHA_JOIN_PROOF_TTL_SECONDS` (default `900`)
  - `RECAPTCHA_VERIFY_URL` (default `https://www.google.com/recaptcha/api/siteverify`)
- FastAPI loads i18n translations to in-memory cache on startup for every `LANG_AVAILABLE` language.
- You can reload i18n cache without restarting backend: `POST /api/i18n/reload`
- Results visibility rule: requester must be active organizer of the competition at request time.
  - If authorized and no data exists, API returns empty `items` and `access_granted = Y`.
  - If unauthorized (or inaccessible competition), API returns neutral empty payload with `access_granted = N`.

Map layer config (admin "Näita kaardil"):
- File: `backend/app/map_layers.json`
- Endpoint: `GET /api/map-layers`
- Config is cached in backend memory (`MAP_LAYERS_CACHE_TTL_SECONDS`, currently 31536000s / 1 year).
- If a layer has `"enabled": false`, it is hidden from UI.
- If a layer URL contains `{MAPYCZ_API_KEY}`, `{MAPTILER_API_KEY}` or `{MML_API_KEY}`, the backend injects
  the matching key from `.env`.
  If key is missing, that layer is automatically omitted from API response.
- Demo-stage note: `map_layers.json` may intentionally contain both well-verified layers and experimental
  third-party candidates so that real devices can be used to compare coverage, speed and rendering quality.
  In this stage, admin and competitor UIs may therefore expose layers whose upstream stability or licensing
  still needs practical validation.
- Supported layer types:
  - `layer_type: "xyz"` (default) -> Leaflet `L.tileLayer(...)`
  - `layer_type: "wms"` -> Leaflet `L.tileLayer.wms(...)` with optional
    `wms_layers`, `wms_format`, `wms_transparent`, `wms_version`
  - `layer_type: "wmts"` -> custom Leaflet tile layer with optional
    `wmts_matrix_set`, `wmts_zoom_offset`, `tile_size`
  - `layer_type: "wmts_fallback"` -> admin-side composite WMTS layer that switches from the primary
    WMTS source to a fallback WMTS source after `fallback_zoom_threshold`
- Optional CRS override per layer: `crs` (for example `EPSG:3301`).
- Current optional providers:
  - `mapycz_outdoor` (Mapy.cz Outdoor)
  - `maptiler_outdoor` (MapTiler Outdoor)
  - `maptiler_topo_v2` (MapTiler Topo)
  - `maptiler_hybrid` (MapTiler Hybrid)
  - `finland_mml_maastokartta` (Finland MML Maastokartta, requires `MML_API_KEY`)
  - `finland_mml_ortokuva` (Finland MML Ortoilmakuva, requires `MML_API_KEY`)
  - `finland_mml_taustakartta` (Finland MML Taustakartta, requires `MML_API_KEY`)
  - `norway_kartverket_topo` (Norway Kartverket topo cache, WebMercator WMTS path)
  - `france_ign_planign` (France IGN Plan IGN via G\u00e9oplateforme WMTS)
  - `france_ign_orthophoto` (France IGN orthophoto via G\u00e9oplateforme WMTS)
  - `latvia_geolatvija_fallback` (Latvia GeoLatvija fallback: `Topo250` low zoom, `ortofoto_kombi` high zoom)
  - `opentopomap` (OpenTopoMap fallback topo layer)
  - `austria_basemap_standard` (Austria basemap.at Standard)
  - `austria_basemap_orthofoto` (Austria basemap.at Orthofoto)
- Currently disabled until a separate validation or access step is completed:
  - `latvia_tapis_background`
    because `tapis.gov.lv/tapis/services/wms` did not expose a working public base-map WMS in practice
    and the official GeoLatvija client uses Latvia topo/ortho through `https://geolatvija.lv/geoserver`
    WMTS layers on `EPSG:3059`, so the old TAPIS/WMS guess was left disabled after the 3059 path replaced it
  - `latvia_geolatvija_topo250`, `latvia_geolatvija_ortho`
    because they were replaced by the temporary composite fallback layer to avoid gray tiles when `Topo250`
    runs out of supported WMTS matrix levels
  - `baltics_openmap_topo`
    because it is a community candidate and was not kept as a default visible layer after validation
  - `lithuania_standard`
    because the candidate standard layer did not match the app's current CRS assumptions
  - `lithuania_ort10lt`
    because it rendered as a gray background in practical testing and was not compatible with the current
    Leaflet/slippy-tile assumptions
  - `austria_basemap_shading`
    because it is better treated as an overlay than as a standalone base map in the current UI
- Latvia note: GeoLatvija runtime config points to `https://geolatvija.lv/geoserver` and the public client
  uses `EPSG:3059` WMTS layers such as `Topo250` and `ortofoto_kombi`. The current admin map now has
  targeted `EPSG:3059` support plus a temporary fallback layer that shows `Topo250` only on the low zoom
  levels where it really exists and switches to `ortofoto_kombi` deeper in. Deeper Latvia topo variants
  (`Topo50_v2`, `Topo10v3`) still depend on upstream LGIA/GeoLatvija service health.
- Not yet configured: Retkikartta was discussed as a potential Finland WMS overlay, but it is not in
  `map_layers.json` yet because a concrete public layer identifier / WMS parameter set was not locked down.
- South Tyrol note: public provincial documentation still points to a legacy BaseMap WMTS path and the current public
  `https://geoservices9.civis.bz.it/geoserver` preview exposes concrete `p_bz-BasemapImagery:TopographicMap-*`
  layers, but practical validation showed that the tested public South Tyrol candidates are technically reachable yet
  visually poor grayscale/legacy maps. They were therefore removed from `map_layers.json` instead of being kept as
  visible demo layers. A clearly usable public HTTPS South Tyrol color basemap or orthophoto layer contract has not
  been confirmed yet from the same official sources.

Competition-specific own map overlay in competitor UI:
- `GET /api/competitor/map-layers?competition_id=...` may add a dynamic map-layer entry when all of these are true:
  - participant map-layers include `maaamet_pohikaart_overlay`;
  - active competition overlay exists and `processing_status = READY`;
  - global base layer `maaamet_pohikaart` is enabled in `map_layers.json`.
- The dynamic competitor-visible layer is returned as:
  - `code = "maaamet_pohikaart_overlay"`
  - `label = "* <display_name>"`
  - `attribution = "<base attribution> | <overlay attribution>"`, kui overlay attribution ei ole tühi; muidu jääb ainult aluskaardi attribution
  - `overlay_composite_base_code = "maaamet_pohikaart"`
  - `overlay_tile_url_template = "/api/competitor/competitions/overlay/tiles/{overlay_id}/{z}/{x}/{y}.png?token=..."`
- The dynamic layer is not a separate global base map; competitor frontend must render it as a composite:
  - base map = `maaamet_pohikaart`
  - overlay = competition-specific tile layer
- Competitor frontend must treat this overlay as a plain map layer on top of EPK:
  - overlay visibility must not depend on GPS availability, current user location or follow mode;
  - follow mode may change only map center movement;
  - user location marker may change only user-location rendering.
  - bundled mobile app mode must resolve relative tile URLs against the configured API base URL, not against the local WebView origin.
- If participant layer selection contains `maaamet_pohikaart_overlay`, backend treats `maaamet_pohikaart` as its technical prerequisite.
- Overlay tile media is served by FastAPI endpoint:
  - `GET /api/competitor/competitions/overlay/tiles/{overlay_id}/{z}/{x}/{y}.png?token=...`
- If current map view is outside the overlay coverage, only the base layer remains visible in that area because matching overlay tiles do not exist there.

Magnetic declination flow:
- `competition_declinations` stores one current declination row per competition.
- The backend schedules an asynchronous refresh after competition meta/date changes and checkpoint create/update/delete events when the competition is active and uses location.
- The refresh center is the arithmetic mean of all checkpoint coordinates with latitude/longitude.
- If stored declination is missing or the stored timestamp is older than `DECLINATION_REFRESH_DAYS`, FastAPI queries the configured BGS WMM JSON service using `DECLINATION_SERVICE_URL_TEMPLATE`.
- The service response is expected to expose `geomagnetic-field-model-result.field-value.declination.value` in degrees east-positive.
- On success, the new declination and timestamp are written back to ORDS, and both `/api/admin/competition-overview` and `/api/competitor/map-checkpoints` expose `declination` plus `declination_last_updated`.
- Frontend compass logic uses `true_heading = magnetic_heading + declination`.

Ubuntu smoke test without Google (dev mode):
1. Set `APP_ENV=dev` and restart backend.
2. Login and store cookie:
   `curl -sS -c cookies.txt -H "Content-Type: application/json" -d '{"email":"test@funo.local"}' http://localhost/api/dev/login`
3. Register:
   `curl -sS -b cookies.txt -H "Content-Type: application/json" -d '{"access_code":"TEST123"}' http://localhost/api/competitions/register`

Error mapping:
- ORA-20031 -> INVALID_ACCESS_CODE
- ORA-20032 -> ACCESS_CODE_LIMIT_REACHED
- ORA-20033 -> ALREADY_REGISTERED
- ORA-20060 -> INVALID_SUBMISSION
- ORA-20061 -> NOT_PARTICIPANT
- ORA-20067 -> INVALID_CHECKPOINT_ORDER
- ORA-00001 on `UX_SUBMISSIONS_COMP_USER_CP_Q` -> DUPLICATE_SUBMISSION
- ORA-20010 -> INVALID_GOOGLE_PROFILE

I18n cache reload:
- Endpoint: `POST /api/i18n/reload`
- Example:
  `curl -sS -X POST "http://localhost:8080/api/i18n/reload"`

Superadmin translations management:
- `GET /api/superadmin/translations?prefix=competitor.&lang=et&include_deleted=N`
- `POST /api/superadmin/translations/upsert`
  - body: `{ "translation_key": "...", "lang_code": "et", "text_value": "..." }`
- `POST /api/superadmin/translations/delete` (soft-delete)
  - body: `{ "translation_key": "...", "lang_code": "et" }`
- These endpoints only write to database (no automatic i18n cache reload).
- After completing translation edits, run `POST /api/i18n/reload` to apply changes to runtime cache.

Database scripts added:
- ORDS handlers: `db/oracle/ords/07_ords_handlers.sql`
- App packages with active-record business checks: `db/oracle/api/05_api_packages_stub.sql`

## Timezone and datetime rules (UTC in DB, local time in UI)

Authoritative rule:
- Database timezone stays UTC.
- Backend/API stores and returns UTC timestamps.
- Frontend displays timestamps in browser local timezone.

Practical implementation in this project:
- Oracle DB runs with `DBTIMEZONE = +00:00` (UTC); this is intentional.
- Admin date input (`dd.mm.yyyy hh:mm`) is interpreted as browser-local time.
- Before sending to API, admin UI converts local input to UTC ISO string (`YYYY-MM-DDTHH:MI:SSZ`).
- ORDS date handler for `/admin/competitions/dates` parses the incoming ISO datetime and stores UTC `timestamp` into `competitions.starts_at` / `competitions.ends_at`.
- FastAPI normalizes ORDS datetime fields by appending `Z` for UTC-like values (keys such as `starts_at`, `ends_at`, `submitted_at`, `created_at`, `updated_at`, `expires_at`, etc.), so frontend parsing is unambiguous.
- Frontend date formatting functions parse API timestamps as UTC and render them in local browser time.
- For soft-delete interval rows where `start_date`/`end_date` are used (for example `competition_participant_map_layers`), timestamps are not truncated to day boundary during writes; time-of-day is preserved.

Comparison rule:
- Any competition-window checks must compare against UTC "now" on server side.
- In package code this is done via:
  `cast((systimestamp at time zone 'UTC') as timestamp)`
  and compared with `starts_at` / `ends_at`.

Why this model:
- Avoids DST ambiguity and duplicate local times.
- Keeps server-side business logic deterministic.
- Allows every user to see times in their own timezone automatically.

## Data visibility rule (soft delete)

Architecture rule for all ORDS endpoints:
- ORDS responses must never return soft-deleted rows.
- Filtering is done in DB/package SQL (`end_date is null or end_date > sysdate`) for soft-deletable tables, not in frontend/backend UI code.
- `submissions` does not use soft delete (`start_date`/`end_date` removed), so no active-row filter applies there.
- If a future UI needs deleted rows, create a separate dedicated ORDS endpoint for that use case.

## Planned Data Model (after current changes)

### Core identity and roles
- `users`
  - `user_id` PK
  - `email` nullable
  - `full_name` nullable
  - `google_sub` nullable
  - `auth_type` not null, check in `('ANON','GOOGLE')`
  - soft-delete/audit: `start_date`, `end_date`, `created_by`, `updated_by`, `created_at`, `updated_at`
- `roles`
  - `role_id` PK, `role_code` unique, `role_name`
  - soft-delete columns: `start_date`, `end_date`
- `user_roles`
  - `user_role_id` PK
  - FK: `user_id -> users`, `role_id -> roles`, `assigned_by -> users`
  - soft-delete columns: `start_date`, `end_date`, `assigned_at`

### Competitions and access
- `competitions`
  - `competition_id` PK
  - `name`, `description`, `type` (`R|S`), `status`
  - location flags: `use_location`, `show_competitor_location`, `radius_m`
  - schedule: `starts_at`, `ends_at`
  - soft-delete/audit columns
- `competition_access_codes`
  - `access_code_id` PK
  - FK: `competition_id -> competitions`, `created_by -> users`
  - `code` globally unique
  - `code_type` in `('COMPETITOR','ORGANIZER')`
  - `status`, `expires_at`, `max_uses`, `used_count`
  - soft-delete columns

Access code generation rule:
- Global uniqueness is enforced in DB (`competition_access_codes.code` + package-level uniqueness check).
- Normal "ensure code exists" flow keeps the existing active code unchanged.
- Explicit admin regeneration flow is separate and must request a new code intentionally; the new code is generated in DB and returned via `POST /admin/access-codes`.
- `competition_organizers`
  - `competition_organizer_id` PK
  - FK: `competition_id -> competitions`, `user_id -> users`, `assigned_by -> users`
  - soft-delete columns
- `competition_declinations`
  - `competition_id` PK, FK: `competition_id -> competitions`
  - `declination` signed degrees east-positive
  - `last_updated` timestamp of the latest successful refresh

### Competition terms (competition-specific, multilingual)
- `competition_terms`
  - `terms_id` PK
  - FK: `competition_id -> competitions`, `created_by/updated_by -> users`
  - `version_no` (> 0), `status` in `('ACTIVE','INACTIVE')`
  - soft-delete/audit columns
- `competition_terms_texts`
  - `terms_text_id` PK
  - FK: `terms_id -> competition_terms`, `created_by/updated_by -> users`
  - `lang_code` validated by regex `^[a-z]{2}(-[A-Z]{2})?$`
  - `terms_text` CLOB
  - soft-delete/audit columns

### Competition participants
- `competition_participants`
  - `competition_participant_id` PK
  - FK: `competition_id -> competitions`, `user_id -> users`, `access_code_id -> competition_access_codes`, `terms_id -> competition_terms`
  - `alias_display` required, non-blank
  - `contact_email` nullable, regex-validated if present
  - `terms_lang_code` required (same lang regex), `terms_accepted_at` required
  - `status`, `joined_at`
  - soft-delete columns: `start_date`, `end_date`

### Competition content
- `checkpoints`
  - `checkpoint_id` PK, FK: `competition_id -> competitions`
  - `title`, `checkpoint_type` (`NORMAL|START|FINISH`; `NULL` handled as `NORMAL`), optional `order_no`, optional location fields (`latitude`, `longitude`, `radius_m`)
  - `location_required` in `('Y','N')`
  - invariant: `1 checkpoint = 1 active interaction`
  - when checkpoint interaction is changed away from `QUESTION` and checkpoint still has an active question, admin flow must require explicit confirmation before that question is soft-deleted
  - soft-delete/audit columns
- `questions`
  - `question_id` PK, FK: `checkpoint_id -> checkpoints`
  - `question_type` in `('TEXT','SINGLE_CHOICE')`
  - optional input constraints: `input_type` in `('TEXT','NUMERIC')`, `input_max_length`, `input_pattern`
  - `points`, `wrong_points`, `status`
  - soft-delete/audit columns
- `question_texts`
  - `question_text_id` PK, FK: `question_id -> questions`
  - `lang_code`, `question_text`
  - soft-delete/audit columns
- `question_options`
  - `option_id` PK, FK: `question_id -> questions`
  - `option_code`, `order_no`, `is_correct` in `('Y','N')`
  - soft-delete/audit columns
- `question_option_texts`
  - `question_option_text_id` PK, FK: `option_id -> question_options`
  - `lang_code`, `option_text`
  - soft-delete/audit columns
- `question_answers`
  - `answer_id` PK, FK: `question_id -> questions`
  - `answer_value`, `is_correct` in `('Y','N')`
  - `normalize_mode` in `('EXACT','TRIM_UPPER','LOWER_TRIM','NUMERIC')`
  - soft-delete/audit columns
- `translations`
  - `translation_id` PK
  - `translation_key`, `lang_code`, `text_value`
  - `lang_code` regex `^[a-z]{2}(-[A-Z]{2})?$`
  - soft-delete/audit columns

### Runtime/result data
- `submissions`
  - `submission_id` PK
  - FK: `competition_id -> competitions`, `checkpoint_id -> checkpoints`, `question_id -> questions`, `user_id -> users`, `selected_option_id -> question_options`, `evaluated_by -> users`
  - answer fields: `answer_text` VARCHAR2(4000), `selected_option_id`
  - scoring fields: `awarded_points`, `is_correct`
  - timestamps: `submitted_at` (äriline sündmuse aeg), `evaluated_at` (tegelik töötlemise või salvestamise aeg)
  - unique business key: `(competition_id, user_id, checkpoint_id, question_id)`
  - no `start_date/end_date` soft-delete columns
- `materials`
  - `material_id` PK
  - optional FK owner: `competition_id` and/or `checkpoint_id`
  - `title`, `material_type`, `uri`, `visibility`
  - soft-delete/audit columns
- `audit_log`
  - `audit_id` PK
  - `entity_type`, `entity_id`, `action_type`
  - FK: `changed_by -> users`
  - `changed_at`, `old_data_json`, `new_data_json`

### Key uniqueness indexes
- `ux_users_email` on `lower(email)`
- `ux_users_google_sub` on `google_sub`
- `ux_roles_code` on `role_code`
- `ux_competition_access_code_global` on `competition_access_codes(code)` (added by migration 11)
- `ux_submissions_comp_user_cp_q` on `submissions(competition_id, user_id, checkpoint_id, question_id)` (added by migration 24)
- Active-record unique indexes (`end_date is null`) for:
  - access codes by `code`
  - organizers by `(competition_id, user_id)`
  - participants by `user_id` (one active competition at a time)
  - participants by `(competition_id, user_id)`
  - participants alias by `(competition_id, nlssort(trim(alias_display), 'NLS_SORT=BINARY_CI'))`
  - terms versions by `(competition_id, version_no)`
  - terms text language by `(terms_id, lower(lang_code))`

## Competition Terms Runtime Flow (Admin + Competitor)

- Admin API endpoints:
  - `GET /api/admin/competitions/terms?competition_id=...&lang_code=...`
  - `POST /api/admin/competitions/terms`
- ORDS routes used by backend:
  - `GET /admin/competitions/terms`
  - `POST /admin/competitions/terms`

Default terms source:
- Backend reads default HTML files from `CONTENT_DEFAULTS_DIR`.
- Expected files: `default_et.html`, `default_en.html`, ... (by `LANG_AVAILABLE`).
- `CONTENT_DEFAULTS_DIR` must be readable inside `fastapi` container.
- In this project, docker-compose mounts:
  - `./frontend_dist -> /app/frontend_dist` (read-only)
  - therefore `CONTENT_DEFAULTS_DIR=/app/frontend_dist/content`

Fallback behavior:
- On admin terms load, if requested language terms are missing, backend loads default file for that language and creates terms via ORDS POST.
- If the file does not exist or is empty, backend does not synthesize any HTML fallback and returns empty terms content.
- This is language-specific file-based fallback (for example `et` and `en` handled independently).
- Admin terms modal preloads all `LANG_AVAILABLE` languages in background, so language switch is immediately editable without changing admin UI language.

Caching:
- Competitor terms endpoint uses server-side in-memory cache:
  - key: `competition_id|lang_code`
  - cache store: `competitor_terms_cache`
- Cache invalidation:
  - `POST /api/admin/competitions/terms` clears competitor terms cache immediately.
  - Manual reset endpoint exists: `POST /api/competitor/terms-cache/reset`
- Competitor UI requests terms on each modal open; backend cache still prevents excessive ORDS load.

Important Oracle JSON note:
- Terms text is CLOB and can exceed 4000 chars.
- JSON responses that include terms text must use `JSON_OBJECT ... RETURNING CLOB` in PL/SQL.
- Without this, ORDS can fail with:
  - `ORA-40478: output value too large (maximum: 4000)`
  - checkpoint `order_no` per competition (only when `order_no` is not null)
  - question/question-option language and option uniqueness indexes

## Competition Route Length Runtime Flow

This section documents the persisted route-length calculation used for competition overview and competitor map payloads.

### Purpose

- The system stores route length as a DB-side snapshot instead of recalculating it on every read.
- The same storage model is used for both competition types:
  - `S` = sequential route in defined checkpoint order
  - `R` = shortest known route through all included checkpoints
- Snapshot includes both the total length and the checkpoint order used for the calculation.

### Data model and settings

- Main table: `competition_routes`
- Supporting settings table: `app_settings`
- Important settings currently read from DB:
  - `ROUTE_R_EXACT_THRESHOLD`
  - `ROUTE_JOB_BATCH_SIZE`
  - `ROUTE_HEURISTIC_SEED_COUNT`
  - `ROUTE_PROCESSING_TIMEOUT_MINUTES`

Important persisted fields in `competition_routes`:
- `calc_status` = `PENDING | PROCESSING | READY | FAILED`
- `route_length_m`
- `algorithm_code`
- `included_checkpoint_count`
- `route_order_json`
- `calculated_source_hash`
- `requested_at`, `started_at`, `calculated_at`
- `calculation_duration_ms`
- `attempt_count`
- `error_message`

### Which checkpoints are included

- Only active checkpoints of the target competition are considered.
- Checkpoint must have both `latitude` and `longitude`.
- If `checkpoint_interaction = QUESTION`, checkpoint must also have an active question.
- This is an intentional business rule: a `QUESTION` checkpoint with coordinates but without an active question is excluded from route calculation and from the route source hash.
- If `checkpoint_interaction <> QUESTION`, the checkpoint may be included without any active question.
- Checkpoints without coordinates are excluded from both the calculation and the source hash.
- Competition type is part of the source hash, so changing `R <-> S` invalidates the old snapshot even if checkpoints themselves did not change.

### Algorithms

`S` type:
- Route is calculated in traversal order.
- Ordering rule is `order_no asc, checkpoint_id asc`.
- `START` and `FINISH` are treated like normal route points if they have coordinates and an active question.
- Stored `algorithm_code` is currently `S_EXACT`.

`R` type:
- If included checkpoint count is `<= ROUTE_R_EXACT_THRESHOLD`, DB uses exact search.
- If included checkpoint count is above the threshold, DB uses heuristic search.
- Route mode variants:
  - open route: no `START`, no `FINISH`
  - start-fixed route: `START` exists, `FINISH` missing
  - finish-fixed route: `FINISH` exists, `START` missing
  - start-finish route: both special points exist
- Stored `algorithm_code` reflects both solver family and mode, for example:
  - `R_EXACT_OPEN`
  - `R_EXACT_START_FINISH`
  - `R_HEUR_OPEN`
  - `R_HEUR_START_FINISH`

### Request and processing flow

- `POST /api/admin/competitions/route/request`
  - intended for queued/background route calculation
  - creates or updates `competition_routes` row to `PENDING`
- `POST /api/admin/competitions/route/calculate-now`
  - calculates immediately and returns the resulting snapshot
  - useful for testing and for immediate recalculation
- `POST /api/admin/competitions/routes/process-pending`
  - manually starts queued batch processing
- DB scheduler job may call the same package function periodically.

### Admin UI usage rules

- Admin “Näita kaardil” uses the persisted route snapshot; it does not recompute route length on modal open.
- Admin competition overview also shows the same persisted route snapshot as a read-only summary line above the checkpoint table.
- When the modal is opened, frontend reloads the latest persisted route snapshot from backend before drawing the modal content.
  - already open modal is not live-updated;
  - close + reopen must reflect the latest DB state without full page reload.
- The overview payload may include `route.current_source_hash` and `route.is_current` so frontend can show whether the stored snapshot is still valid.
- Manual action split:
  - `R` competitions use `POST /api/admin/competitions/route/request` from UI, which only queues the recalculation.
  - `S` competitions use `POST /api/admin/competitions/route/calculate-now` from UI, because the calculation is immediate and cheap.
- When snapshot hash no longer matches the current source hash:
  - admin UI may still show the last known stored length and route order;
  - competitor UI must not show stale route data.
- Admin route-order lines in “Näita kaardil” are drawn from persisted data, not from a live solver call:
  - `S` competitions draw the line directly from checkpoint `order_no` order and show it immediately on modal open;
  - `R` competitions draw the line from persisted `route_order_json` and expose separate show/hide control only when snapshot order exists.
- In admin “Näita kaardil”, route status indicators are UI-only snapshot-state markers:
  - `PENDING` = static dot indicator;
  - `PROCESSING` = spinner indicator;
  - both are rendered on the same line after route text and before the route-length help (`i`) icon.

### Concurrency and recovery rules

- If any `competition_routes` row is already in `PROCESSING`, a new batch run exits immediately without taking more work.
- Before processing, timed-out `PROCESSING` rows older than `ROUTE_PROCESSING_TIMEOUT_MINUTES` are marked `FAILED`.
- Package commits per competition on purpose:
  - first when a row is claimed as `PROCESSING`
  - again after that competition finishes as `READY` or `FAILED`
- This is a deliberate isolation choice so that one failed long-running competition does not roll back the whole batch and so the current status is visible to the next scheduler run.
- Tradeoff: `process_pending_routes` commits inside the processing loop. This is acceptable here because the queue is small and the strict single-processing rule prevents overlapping workers, but it is still a conscious compromise rather than a generic PL/SQL best practice.

### Hash and FastAPI visibility rules

- Oracle computes `calculated_source_hash` from:
  - normalized competition type
  - included checkpoint IDs
  - checkpoint type
  - `order_no`
  - latitude/longitude rounded to 6 decimals
  - canonical row serialization hashed with `SHA-256`
- FastAPI recomputes the same hash from `competitor/map-checkpoints` payload.
- Competitor-facing route data is considered valid only when:
  - ORDS `current_source_hash` matches FastAPI-recomputed hash
  - route snapshot exists
  - snapshot `calculated_source_hash` equals current hash
- If hashes do not match, FastAPI drops `route` from the competitor response instead of exposing stale length data.
- Competitor landing view may show a read-only route-length summary only when:
  - competition uses location (`competitions.use_location = 'Y'`)
  - FastAPI still includes a valid `route` object in cached `map-checkpoints` payload
- Competitor route summary must not trigger an extra ORDS request; frontend reads it from the same cached `map-checkpoints` response as checkpoint map data.
- Competitor mass-start summary must not trigger an extra ORDS request; frontend reads it from the same cached `map-checkpoints` response as checkpoint map data and route summary.


## Server-side caching (authoritative)

This section reflects current behavior in `backend/app/main.py`.

### 1) `i18n_cache`
- Purpose: translations cache for `/api/i18n/translations`.
- Key: language code.
- TTL: no time-based TTL (lives in memory until reload/restart).
- Filled: backend startup.
- Invalidated/reset:
  - `POST /api/i18n/reload` loads a fresh cache snapshot and swaps it in only after all configured languages load successfully.
  - Process restart clears + reloads.

### Multilingual fallback rules (all views)

- UI texts (buttons, headings, static labels):
  1. selected language
  2. `.env` `LANG_DEFAULT`
  3. translation key string

- Data-driven content texts (for example question text and option text):
  1. selected language
  2. `.env` `LANG_DEFAULT`
  3. `---` (must not throw UI error)

Scope:
- Apply this exact fallback order in all multilingual views:
  - `index.html` (competitor)
  - `admin.html`
  - `superadmin.html`
  - `results.html`

### Results view auto-refresh guard

- `frontend_dist/results.html` starts the 60-second auto-refresh loop only when the competition overview loaded at page open says:
  - `status = ACTIVE`
  - `starts_at <= now`
  - `ends_at is null` or `now < ends_at`
- Even in that case, the page stops automatic refresh no later than 1 hour after the page was opened.
- A full page reload starts a fresh 1-hour window.
- The guard is frontend-side on purpose to avoid adding an extra ORDS roundtrip every 60 seconds just to re-check whether polling is still allowed.

### Admin SINGLE_CHOICE option update rules

When updating question options (`replace_question_options_et`), use diff-based updates by `option_code`:
- Existing option (same `option_code`): update `is_correct` and option texts only; do **not** renumber `order_no`.
- New option (new `option_code`): insert with `order_no = max(active order_no) + 1`.
- Missing option (not present in incoming payload): soft-delete option texts and option row.

### Admin multilingual question edit limitation

Current admin question edit flow treats empty non-default-language texts as "no update", not as an explicit delete:
- If `admin-main.js` sends an update for the default language, `question_text` must always be present.
- If a non-default-language question text is cleared in the UI, the frontend currently skips that language update instead of deleting the existing translation row.
- The same practical limitation applies to non-default-language SINGLE_CHOICE option texts in the current admin flow: clearing the field in the UI does not remove an already existing translation in the database.

This is intentional for now to avoid `api.error.invalid_submission` on empty translated question text updates. Explicit deletion of existing non-default-language texts needs a separate end-to-end design and implementation.

Important:
- Keep all changes in one transaction (single commit).
- Do not compact `order_no` gaps after delete (for example `1,2,4,5` is valid).
- This avoids transient unique-index conflicts on active `(question_id, order_no)` during delete/update flows.

### 2) `map_layers_cache`
- Purpose: parsed `backend/app/map_layers.json` (+ API key substitution).
- Key: single global cache object (`items`, `loaded_at`).
- TTL: `MAP_LAYERS_CACHE_TTL_SECONDS = 31536000` (1 year).
- Filled: lazy, first call to `/api/map-layers` or `/api/competitor/map-layers`.
- Invalidated/reset:
  - no dedicated reset endpoint.
  - expires by TTL or process restart.

### 3) `competitor_map_layers_cache`
- Purpose: competition-specific map layer set for competitor.
- Key: `competition_id`.
- TTL: no time-based TTL.
- Filled: first call to `GET /api/competitor/map-layers`.
- Invalidated/reset:
  - `_invalidate_competition_cache(competition_id)` removes entry.
  - `POST /api/admin/competitions/map-layers` removes entry for that competition.
  - process restart clears all.

### 4) `competition_checkpoint_static_cache`
- Purpose: shared competitor static payload for one competition.
- Key: `competition_id`.
- TTL: fallback time-based TTL `COMPETITION_CHECKPOINT_STATIC_CACHE_FALLBACK_TTL_SECONDS = 43200` (12 h), plus normal invalidation and process restart.
- Filled: first request that needs competitor static checkpoint/question content.
- Contents:
  - checkpoint metadata
  - question texts
  - `SINGLE_CHOICE` options
  - effective radii
  - route snapshot / hash metadata
- Important:
  - this cache is user-neutral by design
  - it must not contain participant-specific `is_answered`
- Additive payload fields (backward-compatible):
  - `checkpoint_order_no`
  - `checkpoint_type`
  - `competition_type` (`R|S`)
  - `checkpoint_map_label` (competitor map tooltip text preformatted for the current competition type)
  - `mass_start_at`
  - `current_source_hash`
  - `route`
- `checkpoint_map_label` formatting:
  - applies only to `NORMAL` checkpoints; `START`/`FINISH` stay symbol-only on map.
  - `R` type:
    - if `checkpoint_title` length is `<= 8`, use full title;
    - if length is `> 8`, use first 5 characters + `...`.
  - `S` type:
    - format is `order_no - title`;
    - title part is truncated to maximum 5 characters;
    - no ellipsis is added in `S` type.
- Invalidated/reset:
  - competition-scoped clear via `_invalidate_competition_cache(...)` on checkpoint mutations, competition meta/date updates and question mutations when `competition_id` is present in the admin request.
  - fallback full clear for legacy question/option/answer admin requests that do not carry `competition_id`.
  - stale entry is also lazily refreshed once the 12 h fallback TTL has expired.
  - process restart clears all.
  - cached `route` is treated as display-only snapshot data; FastAPI removes it from payload when source-hash validation no longer matches current checkpoints.

### 5) `participant_checkpoint_state_cache`
- Purpose: participant answered-checkpoint state used to overlay `is_answered` on the static payload and to derive the open-checkpoint list.
- Key: `competition_id:user_id`.
- TTL: `PARTICIPANT_CHECKPOINT_STATE_CACHE_TTL_SECONDS = 900` (15 min).
- Filled: first request per participant after cache miss / restart / invalidation.
- Contents:
  - answered checkpoint id set
- Source semantics:
  - source endpoint is `GET /competitor/checkpoint-state?competition_id=...&user_id=...`
  - ORDS response shape is `{"items":[{"checkpoint_id":...}, ...]}`
  - FastAPI must treat that payload as plain answered checkpoint id list
  - FastAPI must not expect `is_answered` field in that response
- Important implementation rule:
  - helpers that parse `map-checkpoints` / `open-checkpoints` payloads may derive answered state from `is_answered = 'Y'`
  - helpers that parse `checkpoint-state` payload must derive answered state from `checkpoint_id` membership only
  - mixing those two parsing rules causes wrong participant progress decisions such as false `start_required` or false `finished` in the map popup flow
- Invalidated/reset:
  - automatic expiry purge on reads
  - competition-scoped clear via `_invalidate_competition_cache(...)`
  - after successful `POST /api/submissions`, FastAPI updates the participant state in memory immediately for that checkpoint instead of blindly dropping all state
  - process restart clears all

### 6) `open_checkpoints_last_response`
- Purpose: short throttle cache for `GET /api/competitor/open-checkpoints`.
- Key: `competition_id:user_id`.
- TTL: `OPEN_CHECKPOINTS_THROTTLE_SECONDS = 2`.
- Reuse condition: cached response is reused only when request geo signature matches
  (`latitude|longitude|radius_m` normalized to a stable signature).
- Filled: each successful response.
- Additive payload fields may include:
  - `checkpoint_order_no`
  - `checkpoint_type`
  - `competition_type` (`R|S`)
- Invalidated/reset:
  - naturally overwritten by next response.
  - cleared together with competitor cache invalidation on admin content mutations.
  - competition-scoped clear via `_invalidate_competition_cache(...)`.
  - process restart clears all.

### 6a) `POST /api/competitor/checkpoint-access` behavior
- Purpose: pre-validate map checkpoint availability with FastAPI-side filtering.
- Input: `competition_id`, `checkpoint_ids[]`, optional `latitude/longitude/radius_m`.
- Response includes `ords_called: true|false` to show whether any requested checkpoint had to fall back to ORDS because FastAPI could not decide locally.
- Data source:
  - uses the composed map payload built from `competition_checkpoint_static_cache` + `participant_checkpoint_state_cache`.
  - uses ORDS only as a fallback when local checkpoint metadata is insufficient for a FastAPI-side decision.
- Rules:
  - if competition `status <> ACTIVE` -> `can_open=false, reason=not_open`
  - if competition `starts_at > now_utc` -> `can_open=false, reason=not_started`
  - if competition `ends_at <= now_utc` -> `can_open=false, reason=competition_ended`
  - if `FINISH` is already answered -> `can_open=false, reason=finished`
  - if active `START` exists and is not answered yet -> only `START` may open, other map clicks return `reason=start_required`
  - if `competition_type='S'` -> only the next unanswered `NORMAL` checkpoint may open; after all normal checkpoints only `FINISH` may open (`reason=wrong_order` for others)
  - `location_required='N'` can be opened without geo gate.
  - `location_required='Y'` requires geo; far checkpoints are rejected in FastAPI precheck.
- if FastAPI has checkpoint coordinates and effective radius, then an in-radius checkpoint is opened locally (`can_open=true, reason=open`) without an ORDS confirmation roundtrip.
- With `LOG_LEVEL=DEBUG`, backend logs structured `checkpoint_access_trace` rows that show `ords_called`, local-vs-candidate counts, reason distribution, and FastAPI / fallback ORDS timing separately.
- ORDS-side failures in this flow are logged even when debug logging is disabled.

Frontend event-driven refresh notes:
- After successful answer submit, UI updates the answered checkpoint status locally (`is_answered='Y'`) for visible map markers.
- After opening competitor results (`/api/competitor/my-submissions`), UI refreshes map checkpoints from `/api/competitor/map-checkpoints` to keep map answered flags aligned.

### 6b) `GET /api/competitor/open-checkpoints` and `GET /api/competitor/map-checkpoints` response source
- `map-checkpoints` includes `response_source: "cache" | "ords"`.
  - `ords` means at least one source component (competition static payload or participant state) had to be loaded from ORDS for this request.
  - `cache` means both source components were already available in FastAPI memory.
- `open-checkpoints` includes `response_source: "cache" | "fastapi" | "ords"`.
  - `cache` means the short geo-signature throttle cache served the exact same response.
  - `fastapi` means FastAPI built the open list locally from cached static payload + cached participant state.
  - `ords` means one of the underlying source components had to be reloaded from ORDS during this request.
- With `LOG_LEVEL=DEBUG`, backend logs these branches as structured `open_checkpoints_trace` and `map_checkpoints_trace` rows and also includes `static_source` / `state_source`.

### 7) `competitor_terms_cache`
- Purpose: cached terms payload for `GET /api/competitor/terms`.
- Key: `competition_id|lang_code`.
- TTL: no time-based TTL.
- Filled: first terms request per competition/language.
- Invalidated/reset:
  - `POST /api/admin/competitions/terms` clears whole terms cache.
  - manual reset endpoint exists: `POST /api/competitor/terms-cache/reset`.
  - process restart clears all.

Strict UI i18n implementation rule (all views):
- Do not hardcode human-readable UI text in HTML/JS for buttons, headings, labels, dialogs, or messages.
- Use `tr("translation.key")` in JS (no second-argument fallback text).
- For HTML nodes with `data-i18n`, the element text must be the translation key string itself.
- Required pattern example:
  - Correct: `<h2 data-i18n="admin.login.heading">admin.login.heading</h2>`
  - Incorrect: `<h2 data-i18n="admin.login.heading">Admin sisselogimine</h2>`
  - Incorrect: `tr("admin.login.heading", "Admin sisselogimine")`
- Effective fallback chain for UI text is:
  1) selected language
  2) `.env LANG_DEFAULT`
  3) translation key string
- Do not replace or alter icon glyphs/entities while making i18n-only text changes.

Admin contextual info modals:
- Admin field-level help texts use translation keys derived from the existing label key:
  - title: `<label_key>.info_title`
  - body HTML: `<label_key>.info`
- Body HTML is sanitized in browser before render.
- Before sanitizing, admin UI also performs a lightweight structural check for unbalanced or misnested allowed tags.
- If that check fails, the bad HTML is contained to that single info modal body:
  - the page outside the modal must remain unaffected;
  - the modal shows a translated warning and escaped raw source text for easier translation repair.
- Current allowed tags:
  - `p`, `br`, `strong`, `em`, `b`, `i`, `ul`, `ol`, `li`, `span`, `code`
- Current allowed attributes:
  - `class`, `title`
- Do not rely on inline `style`; use shared `assets/app.css` classes instead when formatted emphasis or color is needed.

## Geolocation Distance Logic (checkpoint access + results distance)

This section documents how geographic distance is used in two separate backend flows:
- checkpoint availability ("is competitor close enough to open question?")
- results distance ("how many meters did competitor travel?")

### 1) Checkpoint proximity and question availability

Main API entrypoints:
- `POST /api/competitor/checkpoint-access`
- `GET /api/competitor/open-checkpoints`

FastAPI precheck (`/api/competitor/checkpoint-access`):
- reads checkpoint metadata from the composed `competitor/map-checkpoints` payload built from static checkpoint/question content plus participant answered-state;
- checks per checkpoint:
  - not found -> `can_open=false, reason=not_found`
  - already answered -> `can_open=false, reason=answered`
  - `location_required='N'` -> `can_open=true, reason=no_location_required`
  - missing user location for location-required checkpoint -> `can_open=false, reason=missing_location`
- for location-required checkpoints with coordinates/effective radius available:
  - computes distance with backend `_haversine_meters(lat1, lon1, lat2, lon2)`;
  - compares against effective radius from cached `competitor/map-checkpoints` item `radius_m`;
  - if outside radius -> reject immediately (`reason=too_far`) without ORDS roundtrip;
  - if inside radius -> allow locally (`can_open=true, reason=open`) without ORDS confirmation.
- if checkpoint coordinates are missing, FastAPI falls back to ORDS for that checkpoint.
- if a location-required checkpoint has no usable effective radius (`radius_m <= 0`), FastAPI rejects it locally (`reason=not_open`) and does not forward it to ORDS as a candidate.

Final authority:
- question payload retrieval still happens through `GET /api/competitor/open-checkpoints`;
- that endpoint is now normally built in FastAPI from:
  - shared competition static payload
  - participant answered-state
  - current geolocation
- `checkpoint-access` is therefore a FastAPI-side precheck plus a narrow fallback, not a required ORDS confirmation step for ordinary in-radius map clicks.
- With `LOG_LEVEL=DEBUG`, `GET /api/competitor/open-checkpoints` logs structured `open_checkpoints_trace` rows with `source=cache|fastapi|ords` and separate timing.
- `LOG_LEVEL=DEBUG` is scoped to application traces; noisy third-party transport logs (`httpx`, `httpcore`, `uvicorn.access`) stay suppressed so load testing does not drown in client-library chatter.

Competitor map popup flow:
- map popup open must not trigger an `open-checkpoints` bulk fetch just to decide whether to show the popup answer button.
- popup answer-button visibility is a FastAPI/client-side UI predecision based on cached `competitor/map-checkpoints` data plus the latest known user geolocation.
- competition submit-window gate has the highest priority in popup reasoning:
  - before `starts_at`, popup must show the translated "competition not started yet" reason instead of submit CTA;
  - after `ends_at`, popup must show the translated "competition has ended" reason instead of submit CTA;
  - only when the competition is temporally open may popup continue to `START`, order, answered-state and geofence reasons.
- user geolocation updates must not force content refresh for every closed popup; only currently open popup content should be refreshed on GPS movement.
- after a positive `checkpoint-access` decision, the actual question payload still comes from `open-checkpoints`, but in the normal path that list is assembled locally in FastAPI without an extra ORDS roundtrip.
- for location competitions, `index.html` no longer shows a competitor question list in the middle area; question opening happens from the map only.
- when the clicked checkpoint interaction is `QUESTION`, frontend opens a lightweight question modal on top of the still-open map and submits through the normal `POST /api/submissions` flow.
- when the clicked checkpoint interaction is `CHECK_ONLY`, frontend does not open a question modal; it submits the pass-through action directly from the map popup.
  - successful `CHECK_ONLY` submit is persisted to `submission_events` with `awarded_points = 1`.
- after a successful submit, the question modal closes first and the existing competitor feedback modal is shown on top of the same map view.
- if submit fails, the question modal remains open and shows the error in-place; frontend must not reset the underlying map view state because of that failure.

ORDS/PLSQL side:
- ORDS still remains authoritative for persisted submission/order rules in `submissions`.
- FastAPI mirrors the same open-checkpoint rules locally:
  - spherical distance formula (`6371000 * 2 * asin(sqrt(...))`)
  - `START` gate
  - `S`-type next-checkpoint gate
  - `FINISH` cutoff
- `START` and `FINISH` are answered through normal `submissions` flow and may award points like any other checkpoint;
- `submissions` enforces the same server-authoritative order rule and raises `ORA-20067` on invalid `S`-type checkpoint order.

### 2) Results distance (`total_distance_m`)

Where shown:
- organizer leaderboard (`/api/admin/leaderboard`)
- organizer participant submissions detail (`/api/admin/participant-submissions`)

Authority and calculation location:
- `total_distance_m` is computed in Oracle package/SQL (not in FastAPI);
- FastAPI only forwards returned value.

How distance is computed in DB:
- submission path is ordered by `submitted_at`, then `submission_id`;
- each submission point uses:
  - competitor submitted location (`submissions.latitude/longitude`) when available;
  - fallback to checkpoint location (`checkpoints.latitude/longitude`) when submission location is missing;
- segment distances between consecutive points are summed;
- formula is the same spherical/Haversine-style expression (`6371000 * 2 * asin(sqrt(...))`), but the inner value is clamped to `[0,1]` before `asin` to avoid floating-point domain errors on long result chains;
- result is rounded to meters (`round(sum(...))`).

Competitor submit-popup usage:
- `POST /api/submissions` may expose the same cumulative distance as `total_distance_m`, but only when the just-saved submission row itself contains submitted coordinates.
- If the just-saved submission has no `submissions.latitude/longitude`, competitor popup must hide the distance line even if older submissions would allow total path distance calculation.

Availability flag:
- `distance_available='Y'` only when at least two geo points exist in ordered path;
- otherwise distance is `null` and availability is `N`.

### 3) Performance and ORDS-load behavior

To reduce ORDS pressure (important in limited shared environments):
- `competition_checkpoint_static_cache` collapses repeated checkpoint/question payload loads to one shared competition-scoped fetch;
- `participant_checkpoint_state_cache` keeps participant answered-state small and separate from the static payload;
- `open_checkpoints_last_response` (2 sec throttle by geo signature) coalesces bursts;
- FastAPI precheck drops obviously far checkpoints before ORDS call;
- ORDS retry/backoff (`ORDS_RETRY_ATTEMPTS`, `ORDS_RETRY_BACKOFF_SECONDS`) mitigates transient pool saturation.

### 4) Why two-stage decision exists

FastAPI precheck and `open-checkpoints` assembly are now optimization and presentation helpers built on top of shared static payload + participant state. ORDS/DB remains authoritative for persisted submission validity, scoring and final business enforcement in `submissions`.

## Results ordering rule (authoritative)

This ordering rule must stay identical in:
- organizer leaderboard / results view;
- competitor submit-popup `current_rank`;
- any other rank presentation added later.

Ordering:
- first by `score` descending (more points ranks higher);
- for equal score, by `total_elapsed_seconds` ascending (faster total time ranks higher);
- if both are still equal, implementation may use a stable deterministic fallback such as `user_id` to keep ordering reproducible, but that fallback must not change the displayed business rule above.

## GPX tracks

- FastAPI stores generated GPX 1.1 files under `GPX_STORAGE_DIR`; Docker mounts the host path from `GPX_STORAGE_HOST_DIR` (production default `/srv/fun-o/gpx`).
- GPX files are runtime data and must not be stored in the repository. Only relative paths and small metadata are registered in Oracle.
- Initial geometry is requested from `GPX_ROUTER_URL` with `GPX_ROUTER_PROFILE`. Only checkpoint coordinates are sent to the external router.
- The current `competition_routes` snapshot is authoritative for the eligible checkpoint set and initial order. A stale snapshot blocks GPX generation.
- Admin file writes are atomic. Updating an existing track writes a new UUID file first and changes metadata only after the new file is complete.
- Admin and competitor GPX downloads share a lazy in-process cache with a 2 MiB byte limit and a fixed 72-hour TTL from each load. The cache uses the track ID, storage path and file hash as its key, evicts the least recently used files when full, and serves oversized files from storage. Authorization is checked on every request.
- Download and geometry reads verify the stored SHA-256 hash. Participant download additionally requires both an active participation and `participant_download_enabled='Y'`.
- Deleting a track is a database soft delete. Its physical GPX file is intentionally retained until a separate cleanup policy is introduced.
