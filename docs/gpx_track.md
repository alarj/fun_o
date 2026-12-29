# GPX-trackide koostamine, kuvamine ja muutmine

## 1. Dokumendi eesmärk ja olek

See dokument koondab fun-o GPX-funktsionaalsuse arutelu käigus kokkulepitud nõuded ja kavandatud tehnilise lahenduse.

Dokument on nõuete ja rakendatud esimese versiooni tehniline kirjeldus.

## 2. Funktsionaalsuse eesmärk

Admin peab saama võistluse kontrollpunktidest koostada GPX-track'i, mis:

- läbib valitud kontrollpunkte nõutud järjekorras;
- sisaldab kontrollpunkte GPX waypointidena;
- sisaldab navigeerimiseks kasutatavat detailset track'i;
- on kasutatav näiteks Suunto kellas;
- on admini kaardil kuvatav erinevate aluskaartide ja võistluse oma kaardi peal;
- on pärast esmast koostamist kaardil käsitsi muudetav sõltumata OSM-i teedevõrgust;
- salvestatakse serverisse;
- on adminile allalaaditav;
- võib olla eraldi lubatud ka võistlejale allalaadimiseks.

Ühe võistluse juures võib olla mitu GPX-faili.

## 3. Põhireeglid

### 3.1. GPX-i nimi

Admin määrab GPX-failile eraldi nime.

Nimi salvestatakse andmebaasi ja seda kasutatakse:

- admini GPX-valikus;
- võistleja rakenduse allalaadimisloendis;
- GPX-i `metadata/name` väärtusena;
- GPX-i `trk/name` väärtusena.

Salvestamisel koostab Oracle raja nimest `download_filename` väärtuse, mida FastAPI kasutab allalaadimisvastuse `Content-Disposition` päises. Brauser ja Androidi äpp kasutavad sama nime. Failinimes säilivad tähed, numbrid, tavaline tühik, sidekriips ja alakriips. Muud märgid asendatakse tühikuga, järjestikused tühikud koondatakse ja otstest eemaldatakse. Tühjaks jääva nime korral kasutatakse `rada.gpx`. Koos `.gpx` laiendiga on nimi kuni 255 baiti.

Aktiivse GPX-i nimi peab olema ühe võistluse piires unikaalne. See on vajalik, et GPX-faile saaks admini ja võistleja valikutes üheselt eristada. Soft-delete'itud GPX-i nimi ei takista sama nimega uue aktiivse GPX-i loomist.

### 3.2. GPX-failid ei kuulu Git-reposse

GPX-faile ei tohi luua ega hoida fun-o Git-töökaustas ning neid ei tohi committida.

Failid hoitakse esialgu serveri `/srv` kataloogis, näiteks:

```text
/srv/fun-o/gpx/{competition_id}/{gpx_uuid}.gpx
```

FastAPI konteiner saab sellele välisele kataloogile bind mount'i, näiteks:

```text
/srv/fun-o/gpx:/app/storage/gpx
```

Git-reposse kuuluvad ainult rakenduskood ja storage'i konfiguratsioon, mitte loodud GPX-failid.

### 3.3. Andmebaasis registreerimine

GPX-i olemasolu registreeritakse andmebaasis võistluse juures. GPX XML ise jääb failisüsteemi.

GPX-kirje peab sisaldama vähemalt:

- GPX-i primaarvõtit;
- `competition_id` väärtust;
- admini määratud nime;
- allalaadimise failinime koos `.gpx` laiendiga;
- suhtelist storage'i failiteed;
- GPX-i koostamisel kasutatud kontrollpunktide järjestust JSON-ina;
- track'i tegelikku pikkust;
- võistlejale allalaadimise lubamise tunnust;
- faili SHA-256 räsi tervikluse ja samaaegsuskontrolli jaoks;
- looja ja loomise aega;
- muutja ja muutmise aega;
- tavapäraseid soft-delete'i välju.

GPX-i geomeetriat ei ole vaja Oracle'i tabelisse salvestada. Geomeetria tõeallikas on serveris olev GPX-fail.

### 3.4. Kustutamise elutsükkel

GPX-i kustutamine toimub soft-delete'ina.

- soft-delete'itud GPX-i ei kuvata admini ega võistleja tavavaadetes;
- soft-delete'itud GPX-i ei saa tavavoo kaudu kuvada ega alla laadida;
- GPX-kirje jääb andmebaasi ajaloo säilitamiseks alles;
- GPX-faili esialgu kettalt ei eemaldata;
- võimalik füüsiliste failide puhastus lahendatakse vajaduse korral hilisema eraldi tööna.

## 4. Ligipääs ja allalaadimine

### 4.1. Admin

Admin saab oma võistluse aktiivseid GPX-faile:

- nime järgi valida;
- kaardil kuvada ja peita;
- alla laadida;
- muuta;
- soft-delete'ida;
- hallata nende võistlejale allalaadimise lubamist.

### 4.2. Võistleja

Võistleja rakenduses kuvatakse ainult selle võistluse GPX-failid, mille allalaadimine on admini poolt lubatud.

Vaikimisi ei ole uus GPX võistlejale allalaaditav.

Lubamine toimub sarnaselt võistleja kaardikihtide valikuga. Kuna GPX kuulub juba konkreetsele võistlusele, võib tehnilises andmemudelis piisata GPX-kirje boolean-tunnusest.

GPX-faile ei avaldata nginxist otse staatilise avaliku URL-iga. Allalaadimine toimub FastAPI kaudu pärast õiguste kontrollimist.

Admin saab alla laadida kõiki enda hallatava võistluse GPX-faile. Võistleja saab alla laadida ainult lubatud GPX-faile võistlusel, millega ta on seotud.

## 5. GPX-i esmane koostamine

GPX-i koostamine algab admini „Näita kaardil“ modalist.

### 5.1. S-tüüpi võistlus

S-tüüpi ehk etteantud järjekorraga võistlusel ei saa admin GPX-i koostamisel kontrollpunkte valida, eemaldada ega ümber järjestada.

Reeglid:

- kasutatakse kõiki raja arvutusse kuuluvaid kontrollpunkte;
- järjestus on võistluse `order_no` järjestus;
- START on olemasolul esimene;
- FINISH on olemasolul viimane;
- START-i ega FINISH-it ei saa eemaldada;
- KP-järjestuse modal näitab fikseeritud järjestust, kuid ei kuva valikukaste ega lohistamist.

### 5.2. R-tüüpi võistlus

R-tüüpi ehk vaba järjekorraga võistlusel:

- valitakse vaikimisi kõik raja arvutusse kuuluvad kontrollpunktid;
- vaikimisi järjestus on olemasoleva linnulennulise optimumi `route_order_json`;
- linnulennuline optimum peab olema enne GPX-i koostamist välja arvutatud ja kehtiv;
- NORMAL kontrollpunkte võib valikust eemaldada;
- NORMAL kontrollpunkte saab hiirega lohistades ümber järjestada;
- START ja FINISH on olemasolul valitud ning lukustatud;
- START-i ega FINISH-it ei saa eemaldada ega teise kohta lohistada;
- START-i puudumisel on nimekirja esimene valitud KP track'i algus;
- FINISH-i puudumisel on nimekirja viimane valitud KP track'i lõpp;
- vähemalt kaks kontrollpunkti peab jääma valituks.

Kui admin eemaldab osa NORMAL kontrollpunkte, säilib allesjäänud punktide algne suhteline optimaaljärjestus. Optimumi ei arvutata iga valikumuudatuse järel uuesti. Admin saab allesjäänud punkte käsitsi ümber järjestada.

### 5.3. Ajutine järjestusjoon

KP-de valimise ja ümberjärjestamise ajal kuvatakse admini kaardil ajutised sirged ühendusjooned.

Ajutine joon:

- kasutab olemasoleva S-tüübi järjestusjoone visuaalset loogikat;
- uueneb kohe pärast valiku või järjestuse muutmist;
- kasutab valget halo, markerite juures kärpimist ja ristumiskohtade katkestusi;
- eksisteerib ainult brauseri ajutises olekus;
- ei salvestu andmebaasi ega failisüsteemi.

## 6. Väline marsruutimisteenus

Esialgse detailse track'i koostamiseks kasutatakse avalikku BRouteri teenust ja OSM-i teedevõrku.

Välisele teenusele saadetakse ainult järjestatud koordinaadid. Võistluse ID-d, nime, GPX-i nime ega muid ärilisi metaandmeid ei saadeta.

BRouterit kasutatakse ainult esmase geomeetria loomiseks. Hilisem käsitsi muutmine ei käivita automaatset ümbermarsruutimist.

Põhjus: OSM-is ei pruugi olla kõiki väikseid teid ja radu, mida admin näeb näiteks:

- Eesti põhikaardil;
- ortofotol;
- võistluse oma kaardil;
- reaalselt looduses.

Teenus joonistab track'i nii, nagu oskab. Rakendus ei märgi lõike automaatselt vigaseks, parandamist vajavaks ega kahtlaseks. Admin otsustab ise, kas track vajab muutmist.

Kui tulevikus võetakse kasutusele Eesti põhikaardi vektorandmed või teine marsruutimisteenus, otsustatakse marsruutimise arhitektuur eraldi uuesti.

## 7. GPX-i sisu

Salvestatud GPX peab olema GPX 1.1 formaadis ja sisaldama:

- valitud kontrollpunkte `wpt` elementidena;
- kontrollpunkti kasutajale nähtavat tunnust `name` elemendis;
- Suunto jaoks `type` väärtust `Waypoint`;
- detailset geomeetriat ühe pideva `trk/trkseg` jadana;
- GPX-i nime nii metadata kui track'i nimena;
- vajadusel fun-o tehnilist laiendust, mis seob waypointi ja vastava track point'i sisemise `checkpoint_id` väärtusega.

Kontrollpunkti asukoht peab esinema ka track'i geomeetrias, et waypoint ja track läbiksid sama punkti.

## 8. GPX-track'i kuvamine admini kaardil

### 8.1. Ühe track'i reegel

Admini kaardil saab korraga kuvada ainult ühte salvestatud GPX-track'i.

Teise GPX-i valimine eemaldab eelneva track'i kaardilt ja kuvab uue.

Pärast uue GPX-i koostamist valitakse ja kuvatakse vastloodud track automaatselt.

### 8.2. Eraldi Leafleti kiht

GPX-track kuvatakse eraldi Leafleti pane'is ja kihis. Track'i olek ei tohi sõltuda valitud aluskaardist.

Aluskaardi või CRS-i vahetamisel luuakse GPX-kiht uuesti samadest WGS84 koordinaatidest. Seetõttu saab sama track'i kuvada:

- Maa- ja Ruumiameti põhikaardil;
- ortofotol;
- OSM-i kaardil;
- võistluse oma kaardil;
- teistel fun-o seadistatud aluskaartidel.

### 8.3. Kihijärjekord

Soovitud üldine kihijärjekord on:

```text
aluskaart / ortofoto
võistluse oma kaart
GPX-track
KP tähised ja rõngad
START / FINISH tähised
popupid
```

Track peab asuma KP tähistest allpool. KP marker peab kattumise korral saama kliki enne track'i.

### 8.4. Track'i visuaal ja klikiala

Track peab olema eri taustadel, sealhulgas ortofotol, loetav. Seetõttu koosneb track'i renderdus kolmest kattuvast polylinest:

1. kitsas valge halo;
2. värviline põhijoon;
3. nähtamatu ja laiem klikiala.

Näidisparameetrid, mis tuleb visuaalselt üle testida:

```text
halo       5 px, valge
põhijoon   3 px, värviline
klikiala  14 px, läbipaistev
```

Halo ja põhijoon ei ole interaktiivsed. Nähtamatu klikiala on interaktiivne. Nii on track visuaalselt kitsas, kuid hiire ja puuteekraaniga valitav.

Track'i klikk on reserveeritud ainult track'i muutmiseks. Track'i klikk ei ava infopopupi, allalaadimist ega muid tegevusi.

## 9. KP-de kuvamine ja peitmine

Admini „Näita kaardil“ vaatesse lisandub eraldi tegevus:

```text
Kuva KP-d / Peida KP-d
```

See on eraldi olemasolevast „Ava tähised“ funktsioonist, mis avab või sulgeb KP popupid.

KP-de peitmisel eemaldatakse kaardilt ajutiselt:

- NORMAL KP tähised;
- START ja FINISH tähised;
- KP raadiused;
- KP järjekorratähised;
- KP popupid.

GPX-track jääb nähtavaks ja klikitavaks. Funktsionaalsus on vajalik eelkõige selleks, et KP piirkonnas saaks track'i valida ja täpsustada ilma KP markeri klikiürituseta.

KP-de kuvamise või peitmise valik ei muuda GPX-faili ega kontrollpunktide valikut.

## 10. Track'i käsitsi muutmine

### 10.1. Üldreegel

Track'i muutmine on lõigupõhine ja ei sõltu OSM-i teedevõrgust.

Admin peab saama track'i lõiku:

- lisada;
- muuta;
- eemaldada.

Track peab pärast kõiki operatsioone jääma pidevaks. Track'i keskele ei tohi tekkida katkestust.

### 10.2. Ühtne asendusoperatsioon

Lisamine, muutmine ja eemaldamine realiseeritakse ühe ühise operatsioonina: valitud track'i vahemiku sisemise geomeetria asendamine.

Näide:

```text
A → B → C → D
```

Toimingute tähendus:

- lisamine: `A → D` asendatakse kujuga `A → B → C → D`;
- muutmine: olemasolevad B ja C asendatakse uute vahepunktidega;
- eemaldamine: B ja C kustutatakse ning tulemuseks jääb sirglõik `A → D`.

Lõigu eemaldamine ei tähenda GPX track segment'i katkestamist.

### 10.3. Kasutajaliidese töövoog

1. Admin klikib track'il muudetava vahemiku alguspunkti A.
2. Admin klikib track'il muudetava vahemiku lõpp-punkti D.
3. Valitud vahemik tõstetakse visuaalselt esile.
4. Admin saab:
   - lisada kaardiklõpsudega uusi vahepunkte;
   - lohistada vahepunkte;
   - eemaldada üksikuid vahepunkte;
   - eemaldada kõik vahepunktid ning saada sirglõigu A–D;
   - joonistada valitud lõigu uuesti.
5. „Rakenda“ muudab track'i brauseris kuvatavat eelvaadet.
6. „Salvesta“ saadab muudatuse backendile.
7. „Loobu“ taastab serveris oleva viimase salvestatud geomeetria.

Kõiki GPX track point'e ei kuvata korraga lohistatavate markeritena. Suurel track'il võib neid olla tuhandeid ning selline UI oleks aeglane ja raskesti kasutatav.

### 10.4. Kontrollpunktide kaitse

Track'i muutmine ei tohi eemaldada ega vahele jätta valitud kontrollpunkti.

Kui valitud A–D vahemiku sisse jääb mõni GPX-i kontrollpunkt, ei lubata seda vahemikku ühe operatsiooniga asendada. Admin peab muutma track'i kontrollpunkti kummalgi küljel eraldi.

Kontrollpunktid ise ei ole vabalt lohistatavad track point'id.

### 10.5. Backendile saadetav muudatus

Backendile võib saata kogu geomeetria asemel väikese asendusoperatsiooni:

```json
{
  "gpx_id": 123,
  "version": "serveris-oleva-faili-versioon",
  "start_index": 420,
  "end_index": 510,
  "replacement_points": [
    {"latitude": 59.4412, "longitude": 24.5321},
    {"latitude": 59.4420, "longitude": 24.5298}
  ]
}
```

Tühi `replacement_points` tähendab, et `start_index` ja `end_index` vahele jäävad punktid eemaldatakse ning piirpunktid ühendatakse sirgjoonega.

Versioonitunnus kaitseb sama GPX-i samaaegse muutmise korral vaikse ülekirjutamise eest.

### 10.6. Olemasoleva GPX-i uuendamine või uue loomine

Muudetud track'i salvestamisel peab admin saama valida kahe tegevuse vahel:

- **uuenda olemasolevat GPX-i** – sama GPX-kirje jääb kasutusse, uus versioon kirjutatakse uue UUID-failina ja kirje suunatakse pärast edukat valideerimist uuele failile; vana fail jääb esialgu alles;
- **salvesta uue GPX-ina** – admin sisestab uue, sama võistluse aktiivsete GPX-ide seas unikaalse nime ning luuakse uus DB-kirje ja uus füüsiline GPX-fail; algne GPX jääb muutmata.

Uue GPX-ina salvestatud fail ei ole vaikimisi võistlejale allalaaditav, sõltumata lähte-GPX-i seadest.

## 11. Salvestamise töökindlus

GPX-i koostamisel või muutmisel:

1. luuakse uus sisu ajutisse faili;
2. valideeritakse XML ja GPX-i struktuur;
3. kontrollitakse, et kõik valitud kontrollpunktid on õiges järjekorras endiselt track'il;
4. arvutatakse track'i uus pikkus;
5. olemasoleva GPX-i uuendamisel kirjutatakse uus UUID-fail atomaarse failivahetusega ning DB-kirje suunatakse sellele alles pärast faili valmimist;
6. uue GPX-ina salvestamisel luuakse uus fail uue UUID-ga ning algset faili ei muudeta;
7. DB-metaandmed lisatakse või uuendatakse pärast edukat faili valideerimist ja paigaldamist.

Ebaõnnestunud väliskutse või vigane muudatus ei tohi rikkuda ega kustutada viimast töötavat GPX-faili.

Kui GPX on võistlejale lubatud, peab võistleja nägema ainult viimast edukalt salvestatud versiooni. Brauseris pooleli olevat muudatust ei avaldata.

## 12. Turva- ja valideerimisreeglid

Backend ei usalda frontendist saadetud koordinaate, checkpoint ID-sid, competition ID-d ega failiteed ilma kontrollita.

Vajalikud kontrollid:

- kasutajal on õigus võistlust administreerida;
- GPX-i aktiivne nimi on sama võistluse piires unikaalne;
- kõik checkpoint ID-d kuuluvad samale võistlusele;
- S-tüübi järjestus vastab võistluse `order_no` järjestusele;
- START ja FINISH paiknevad nõutud kohtadel;
- R-tüübil ei ole START-i ega FINISH-it eemaldatud;
- track sisaldab vähemalt kahte punkti;
- kõik koordinaadid on lõplikud arvud ja WGS84 lubatud vahemikus;
- ükski kohustuslik checkpoint ei kao track'ilt;
- GPX-faili tee lahendatakse ainult seadistatud storage'i juure alla;
- välise routeri vastuse suurus ja töötlemisaeg on piiratud;
- GPX-i lugemisel ja kirjutamisel kasutatakse UTF-8 kodeeringut.

## 13. i18n ja UI reeglid

Kõik uued ekraanitekstid peavad tulema tõlgete süsteemist. Koodis ei kasutata ekraanitekstide fallback-väärtusi.

Iga uus label peab olema unikaalne vastavalt projekti i18n reeglitele. Vajalikud tekstigrupid hõlmavad vähemalt:

- GPX-i koostamise tegevused;
- GPX-i nime väli;
- GPX-ide valik ja haldus;
- võistlejale allalaadimise lubamine;
- KP-de kuvamine ja peitmine;
- track'i lisamise, muutmise ja eemaldamise tegevused;
- muutmise rakendamine, salvestamine ja katkestamine;
- valideerimis- ja veateated;
- võistleja GPX-allalaadimisloend.

Admini uued ühised stiilid lisatakse faili `frontend_dist/assets/app.css`. Võistleja `index.html` ei kasuta seda stylesheet'i ning võistleja UI stiilid tuleb lahendada selle olemasoleva struktuuri järgi.

## 14. Seos olemasoleva fun-o loogikaga

Taaskasutada tuleb:

- olemasolevat `competition_routes.route_order_json` linnulennulise optimumi jaoks;
- S-tüübi `order_no` järjestust;
- START/FINISH ärireegleid;
- admini „Näita kaardil“ modali;
- olemasolevat `drawRouteForOrderedPoints` ajutiste järjestusjoonte jaoks;
- olemasolevat kaardikihtide ja võistluse oma kaardi vahetamise loogikat;
- võistlejale lubatud kaardikihtide halduse UI-mustrit;
- FastAPI sessiooni- ja adminiõiguste kontrolli;
- Oracle/ORDS arhitektuuri GPX-metaandmete haldamiseks.

GPX-failide suuri geomeetriaid ei saadeta ORDS-i ega salvestata Oracle'i. ORDS-i kaudu liigub ainult GPX-kirje minimaalne metaandmestik.

## 15. Teadlikult välistatud või hilisemad teemad

Praeguse disaini osa ei ole:

- automaatne hinnang, kas BRouteri lõik on õige või parandamist vajav;
- automaatne ringide või ebatõenäoliste lõikude tuvastamine;
- käsitsi muudetud lõigu automaatne tagasi sobitamine OSM-i teedele;
- Eesti põhikaardi vektorandmetel põhinev marsruutimine;
- mitme GPX-track'i samaaegne kuvamine admini kaardil;
- GPX-failide hoidmine Git-repos;
- GPX-geomeetria hoidmine Oracle'i tabelis.

## 16. Rakenduse konfiguratsioon ja paigalduspiir

- FastAPI loeb GPX seaded olemasolevast `.env` failist; näidisväärtused on `.env.example` failis.
- Kasutatavad võtmed on `GPX_STORAGE_DIR`, `GPX_STORAGE_HOST_DIR`, `GPX_ROUTER_URL`, `GPX_ROUTER_PROFILE`, `GPX_ROUTER_TIMEOUT_SECONDS` ja `GPX_ROUTER_MAX_RESPONSE_BYTES`.
- Rakendus ei paigalda ise Oracle'i skeemi, pakette ega ORDS handlereid. SQL-failid valmistatakse ette ning paigaldatakse eraldi SQL Developeri kaudu.
- Uusi tõlkeid ei lisata migratsiooni- ega seed-faili. Vajalikud `INSERT` laused antakse paigaldajale eraldi.

Värskes keskkonnas loob tabeli `competition_gpx_tracks`, selle sequence'i ja indeksid `db/oracle/schema/04_app_schema_ddl.sql` kasutajana `FUNO_APP`.

Olemasolevas keskkonnas käivita järgmised sammud SQL Developeris kasutajana `FUNO_APP`.

1. Kui veerg `download_filename` puudub, lisa see.

   ```sql
   alter table competition_gpx_tracks
     add (download_filename varchar2(255 byte));
   ```

2. Käivita `db/oracle/api/06_gpx_tracks.sql` käsuga **Run Script (F5)** ja veendu, et paketi spetsifikatsioon ja keha kompileerusid veatult.
3. Täida puuduvad failinimed ja lisa `NOT NULL`, kui veerg lubab veel tühje väärtusi.

   ```sql
   update competition_gpx_tracks
      set download_filename = pkg_gpx_tracks.make_download_filename(display_name)
    where download_filename is null;

   alter table competition_gpx_tracks
     modify (download_filename not null);
   ```

Värskes keskkonnas käivita pärast paketi paigaldamist `db/oracle/security/18_grant_gpx_tracks.sql` kasutajana `FUNO_APP` ja `db/oracle/ords/07_ords_handlers.sql` kasutajana `FUNO_API`.

## 17. Hiljem täpsustatavad detailid

Järgmised detailid ei pea olema enne töö alustamist lõplikult otsustatud. Need saab kinnitada realiseerimise ja tegelikel kaartidel testimise käigus:

- täpne track'i värv, joone paksus ja halo mõõt pärast tegelikel kaartidel testimist;
- GPX-i nime ja allalaadimisnupu täpne paigutus admini ning võistleja UI-s;
- võistleja GPX-allalaadimise ajalised piirangud, kui neid on vaja;
- maksimaalne KP-de arv, kui tegelik kasutus näitab eraldi piirangu vajadust.
