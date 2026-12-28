-- 17_competition_gpx_tracks.sql
-- Run as FUNO_APP. Existing environments only; fresh installs use 04_app_schema_ddl.sql.

create sequence seq_competition_gpx_tracks start with 1 increment by 1;

create table competition_gpx_tracks (
  gpx_track_id number primary key,
  competition_id number not null,
  display_name varchar2(300) not null,
  storage_rel_path varchar2(1000) not null,
  checkpoint_order_json clob not null,
  route_length_m number not null,
  participant_download_enabled varchar2(1) default 'N' not null,
  file_sha256 varchar2(64) not null,
  start_date date default cast((systimestamp at time zone 'UTC') as date) not null,
  end_date date,
  created_by number not null,
  updated_by number,
  created_at timestamp default systimestamp not null,
  updated_at timestamp,
  constraint fk_gpx_tracks_comp foreign key (competition_id) references competitions(competition_id),
  constraint fk_gpx_tracks_created_by foreign key (created_by) references users(user_id),
  constraint fk_gpx_tracks_updated_by foreign key (updated_by) references users(user_id),
  constraint chk_gpx_tracks_dates check (end_date is null or end_date >= start_date),
  constraint chk_gpx_tracks_download check (participant_download_enabled in ('Y', 'N')),
  constraint chk_gpx_tracks_length check (route_length_m >= 0),
  constraint chk_gpx_tracks_order_json check (checkpoint_order_json is json)
);

create unique index ux_active_gpx_track_name on competition_gpx_tracks (
  case when end_date is null then competition_id end,
  case when end_date is null then nlssort(trim(display_name), 'NLS_SORT=BINARY_CI') end
);

create index ix_gpx_tracks_comp_active on competition_gpx_tracks (
  competition_id,
  end_date,
  gpx_track_id
);
