insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_btn', 'et', 'GPX-rada', trunc(sysdate), systimestamp);

insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_btn', 'en', 'GPX track', trunc(sysdate), systimestamp);

insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_title', 'et', 'Vali GPX-rada', trunc(sysdate), systimestamp);

insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_title', 'en', 'Select a GPX track', trunc(sysdate), systimestamp);

insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_close_btn', 'et', 'Sulge', trunc(sysdate), systimestamp);

insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_close_btn', 'en', 'Close', trunc(sysdate), systimestamp);

insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_load_failed_msg', 'et', 'GPX-rada ei õnnestunud kaardile laadida.', trunc(sysdate), systimestamp);

insert into translations (translation_id, translation_key, lang_code, text_value, start_date, created_at)
values (seq_translations.nextval, 'competitor.map.gpx_load_failed_msg', 'en', 'Could not load the GPX track on the map.', trunc(sysdate), systimestamp);
