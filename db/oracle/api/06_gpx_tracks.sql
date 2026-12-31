-- 06_gpx_tracks.sql
-- Run as FUNO_APP once competition_gpx_tracks exists (created by db/oracle/schema/04_app_schema_ddl.sql on fresh installs).

create or replace package pkg_gpx_tracks as
  function make_download_filename(p_display_name in varchar2) return varchar2;

  procedure list_admin_json(
    p_competition_id in number,
    p_user_id in number,
    o_items_json out clob
  );

  procedure get_admin_json(
    p_gpx_track_id in number,
    p_user_id in number,
    o_item_json out clob
  );

  procedure create_track(
    p_competition_id in number,
    p_display_name in varchar2,
    p_storage_rel_path in varchar2,
    p_checkpoint_order_json in clob,
    p_route_length_m in number,
    p_file_sha256 in varchar2,
    p_created_by in number,
    o_gpx_track_id out number
  );

  procedure update_track(
    p_gpx_track_id in number,
    p_display_name in varchar2,
    p_storage_rel_path in varchar2,
    p_checkpoint_order_json in clob,
    p_route_length_m in number,
    p_file_sha256 in varchar2,
    p_expected_file_sha256 in varchar2,
    p_updated_by in number
  );

  procedure set_participant_download(
    p_gpx_track_id in number,
    p_enabled in varchar2,
    p_updated_by in number
  );

  procedure soft_delete_track(
    p_gpx_track_id in number,
    p_deleted_by in number
  );

  procedure list_participant_json(
    p_competition_id in number,
    p_user_id in number,
    o_items_json out clob
  );

  procedure get_participant_json(
    p_gpx_track_id in number,
    p_user_id in number,
    o_item_json out clob
  );
end pkg_gpx_tracks;
/

create or replace package body pkg_gpx_tracks as
  function make_download_filename(p_display_name in varchar2) return varchar2 is
    c_extension constant varchar2(4) := '.gpx';
    c_max_stem_bytes constant pls_integer := 255 - lengthb(c_extension);
    l_stem varchar2(32767);
  begin
    l_stem := regexp_replace(compose(p_display_name), '(\.gpx)+[[:space:]]*$', null, 1, 0, 'i');
    l_stem := trim(regexp_replace(l_stem, '[^[:alpha:][:digit:]_-]+', ' '));

    while lengthb(l_stem) > c_max_stem_bytes loop
      l_stem := substrc(l_stem, 1, lengthc(l_stem) - 1);
    end loop;

    return coalesce(rtrim(l_stem), 'rada') || c_extension;
  end;

  procedure assert_organizer(p_competition_id in number, p_user_id in number) is
    l_now_utc_date date;
    l_count number;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select count(*)
      into l_count
      from competition_organizers co
     where co.competition_id = p_competition_id
       and co.user_id = p_user_id
       and co.start_date <= l_now_utc_date
       and (co.end_date is null or co.end_date > l_now_utc_date);
    if l_count = 0 then
      raise_application_error(-20230, 'active organizer relation not found');
    end if;
  end;

  procedure assert_participant(p_competition_id in number, p_user_id in number) is
    l_now_utc_date date;
    l_count number;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select count(*)
      into l_count
      from competition_participants cp
     where cp.competition_id = p_competition_id
       and cp.user_id = p_user_id
       and cp.status = 'ACTIVE'
       and cp.start_date <= l_now_utc_date
       and (cp.end_date is null or cp.end_date > l_now_utc_date);
    if l_count = 0 then
      raise_application_error(-20231, 'active participant relation not found');
    end if;
  end;

  procedure add_audit(
    p_gpx_track_id in number,
    p_action in varchar2,
    p_user_id in number,
    p_data in clob
  ) is
  begin
    insert into audit_log(
      audit_id, entity_type, entity_id, action_type, changed_by, changed_at, new_data_json
    ) values (
      seq_audit_log.nextval, 'COMPETITION_GPX_TRACK', p_gpx_track_id,
      p_action, p_user_id, systimestamp, p_data
    );
  end;

  function track_json(p_gpx_track_id in number) return clob is
    l_now_utc_date date;
    l_json clob;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select json_object(
             'gpx_track_id' value gt.gpx_track_id,
             'competition_id' value gt.competition_id,
             'display_name' value gt.display_name,
             'download_filename' value gt.download_filename,
             'storage_rel_path' value gt.storage_rel_path,
             'checkpoint_order_json' value gt.checkpoint_order_json format json,
             'route_length_m' value gt.route_length_m,
             'participant_download_enabled' value gt.participant_download_enabled,
             'file_sha256' value gt.file_sha256,
             'created_at' value to_char(gt.created_at, pkg_common.c_iso_ts_format),
             'updated_at' value case when gt.updated_at is not null then to_char(gt.updated_at, pkg_common.c_iso_ts_format) end
             returning clob
           )
      into l_json
      from competition_gpx_tracks gt
     where gt.gpx_track_id = p_gpx_track_id
       and gt.start_date <= l_now_utc_date
       and (gt.end_date is null or gt.end_date > l_now_utc_date);
    return l_json;
  end;

  procedure list_admin_json(
    p_competition_id in number,
    p_user_id in number,
    o_items_json out clob
  ) is
    l_now_utc_date date;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    assert_organizer(p_competition_id, p_user_id);
    select json_arrayagg(
             json_object(
               'gpx_track_id' value gt.gpx_track_id,
               'display_name' value gt.display_name,
               'route_length_m' value gt.route_length_m,
               'participant_download_enabled' value gt.participant_download_enabled,
               'file_sha256' value gt.file_sha256,
               'created_at' value to_char(gt.created_at, pkg_common.c_iso_ts_format),
               'updated_at' value case when gt.updated_at is not null then to_char(gt.updated_at, pkg_common.c_iso_ts_format) end
             ) returning clob
           )
      into o_items_json
      from competition_gpx_tracks gt
     where gt.competition_id = p_competition_id
       and gt.start_date <= l_now_utc_date
       and (gt.end_date is null or gt.end_date > l_now_utc_date)
     order by lower(gt.display_name), gt.gpx_track_id;
    if o_items_json is null then o_items_json := '[]'; end if;
  end;

  procedure get_admin_json(
    p_gpx_track_id in number,
    p_user_id in number,
    o_item_json out clob
  ) is
    l_now_utc_date date;
    l_competition_id number;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select competition_id into l_competition_id
      from competition_gpx_tracks
     where gpx_track_id = p_gpx_track_id
       and start_date <= l_now_utc_date
       and (end_date is null or end_date > l_now_utc_date);
    assert_organizer(l_competition_id, p_user_id);
    o_item_json := track_json(p_gpx_track_id);
  exception
    when no_data_found then o_item_json := '{}';
  end;

  procedure create_track(
    p_competition_id in number,
    p_display_name in varchar2,
    p_storage_rel_path in varchar2,
    p_checkpoint_order_json in clob,
    p_route_length_m in number,
    p_file_sha256 in varchar2,
    p_created_by in number,
    o_gpx_track_id out number
  ) is
    l_now_utc_date date;
    l_checkpoint_order json_array_t;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    assert_organizer(p_competition_id, p_created_by);
    if trim(p_display_name) is null or length(trim(p_display_name)) > 300 then
      raise_application_error(-20232, 'invalid GPX display name');
    end if;
    if trim(p_storage_rel_path) is null or trim(p_file_sha256) is null then
      raise_application_error(-20233, 'GPX file metadata is required');
    end if;
    if p_checkpoint_order_json is null then
      raise_application_error(-20234, 'invalid GPX checkpoint order');
    end if;
    begin
      l_checkpoint_order := json_array_t.parse(p_checkpoint_order_json);
    exception
      when others then raise_application_error(-20234, 'invalid GPX checkpoint order');
    end;
    o_gpx_track_id := seq_competition_gpx_tracks.nextval;
    insert into competition_gpx_tracks(
      gpx_track_id, competition_id, display_name, download_filename, storage_rel_path,
      checkpoint_order_json, route_length_m, participant_download_enabled,
      file_sha256, start_date, created_by, created_at
    ) values (
      o_gpx_track_id, p_competition_id, trim(p_display_name),
      make_download_filename(p_display_name), trim(p_storage_rel_path),
      p_checkpoint_order_json, greatest(0, round(p_route_length_m)), 'N',
      lower(trim(p_file_sha256)), l_now_utc_date, p_created_by, systimestamp
    );
    add_audit(o_gpx_track_id, 'CREATE', p_created_by,
      to_clob(json_object('competition_id' value p_competition_id, 'display_name' value trim(p_display_name))));
  end;

  procedure update_track(
    p_gpx_track_id in number,
    p_display_name in varchar2,
    p_storage_rel_path in varchar2,
    p_checkpoint_order_json in clob,
    p_route_length_m in number,
    p_file_sha256 in varchar2,
    p_expected_file_sha256 in varchar2,
    p_updated_by in number
  ) is
    l_now_utc_date date;
    l_competition_id number;
    l_checkpoint_order json_array_t;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select competition_id into l_competition_id
      from competition_gpx_tracks
     where gpx_track_id = p_gpx_track_id
       and start_date <= l_now_utc_date
       and (end_date is null or end_date > l_now_utc_date);
    assert_organizer(l_competition_id, p_updated_by);
    if trim(p_display_name) is null or length(trim(p_display_name)) > 300 then
      raise_application_error(-20232, 'invalid GPX display name');
    end if;
    begin
      l_checkpoint_order := json_array_t.parse(p_checkpoint_order_json);
    exception
      when others then raise_application_error(-20234, 'invalid GPX checkpoint order');
    end;
    update competition_gpx_tracks
       set display_name = trim(p_display_name),
           download_filename = make_download_filename(p_display_name),
           storage_rel_path = trim(p_storage_rel_path),
           checkpoint_order_json = p_checkpoint_order_json,
           route_length_m = greatest(0, round(p_route_length_m)),
           file_sha256 = lower(trim(p_file_sha256)),
           updated_by = p_updated_by,
           updated_at = systimestamp
     where gpx_track_id = p_gpx_track_id
       and file_sha256 = lower(trim(p_expected_file_sha256))
       and (end_date is null or end_date > l_now_utc_date);
    if sql%rowcount = 0 then
      raise_application_error(-20235, 'GPX track was changed concurrently');
    end if;
    add_audit(p_gpx_track_id, 'UPDATE', p_updated_by,
      to_clob(json_object('display_name' value trim(p_display_name))));
  exception
    when no_data_found then raise_application_error(-20236, 'GPX track not found');
  end;

  procedure set_participant_download(
    p_gpx_track_id in number,
    p_enabled in varchar2,
    p_updated_by in number
  ) is
    l_now_utc_date date;
    l_competition_id number;
    l_enabled varchar2(1);
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select competition_id into l_competition_id
      from competition_gpx_tracks
     where gpx_track_id = p_gpx_track_id
       and (end_date is null or end_date > l_now_utc_date);
    assert_organizer(l_competition_id, p_updated_by);
    l_enabled := case when upper(trim(p_enabled)) = 'Y' then 'Y' else 'N' end;
    update competition_gpx_tracks
       set participant_download_enabled = l_enabled,
           updated_by = p_updated_by,
           updated_at = systimestamp
     where gpx_track_id = p_gpx_track_id;
    add_audit(p_gpx_track_id, 'SET_DOWNLOAD', p_updated_by,
      to_clob(json_object('participant_download_enabled' value l_enabled)));
  end;

  procedure soft_delete_track(
    p_gpx_track_id in number,
    p_deleted_by in number
  ) is
    l_now_utc_date date;
    l_competition_id number;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select competition_id into l_competition_id
      from competition_gpx_tracks
     where gpx_track_id = p_gpx_track_id
       and (end_date is null or end_date > l_now_utc_date);
    assert_organizer(l_competition_id, p_deleted_by);
    update competition_gpx_tracks
       set end_date = greatest(start_date, l_now_utc_date),
           updated_by = p_deleted_by,
           updated_at = systimestamp
     where gpx_track_id = p_gpx_track_id;
    add_audit(p_gpx_track_id, 'DELETE', p_deleted_by, null);
  end;

  procedure list_participant_json(
    p_competition_id in number,
    p_user_id in number,
    o_items_json out clob
  ) is
    l_now_utc_date date;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    assert_participant(p_competition_id, p_user_id);
    select json_arrayagg(
             json_object(
               'gpx_track_id' value gt.gpx_track_id,
               'display_name' value gt.display_name,
               'route_length_m' value gt.route_length_m
             ) returning clob
           )
      into o_items_json
      from competition_gpx_tracks gt
     where gt.competition_id = p_competition_id
       and gt.participant_download_enabled = 'Y'
       and gt.start_date <= l_now_utc_date
       and (gt.end_date is null or gt.end_date > l_now_utc_date)
     order by lower(gt.display_name), gt.gpx_track_id;
    if o_items_json is null then o_items_json := '[]'; end if;
  end;

  procedure get_participant_json(
    p_gpx_track_id in number,
    p_user_id in number,
    o_item_json out clob
  ) is
    l_now_utc_date date;
    l_competition_id number;
  begin
    l_now_utc_date := cast((systimestamp at time zone 'UTC') as date);
    select competition_id into l_competition_id
      from competition_gpx_tracks
     where gpx_track_id = p_gpx_track_id
       and participant_download_enabled = 'Y'
       and start_date <= l_now_utc_date
       and (end_date is null or end_date > l_now_utc_date);
    assert_participant(l_competition_id, p_user_id);
    o_item_json := track_json(p_gpx_track_id);
  exception
    when no_data_found then o_item_json := '{}';
  end;
end pkg_gpx_tracks;
/
