local common = import 'common.libsonnet';
local basic = import 'grafana/basic.libsonnet';
local layout = import 'grafana/layout.libsonnet';

local durationQuery = |||
  SELECT
    date_trunc('week', collector_tstamp) as time,
    round(quantileExact(0.9)(duration)) as p90,
    round(quantileExact(0.8)(duration)) as p80,
    round(quantileExact(0.5)(duration)) as p50,
    round(quantileExact(0.3)(duration)) as p30,
    round(avg(duration)) as avg
  FROM
    (
      SELECT
        collector_tstamp,
        visitParamExtractFloat(custom_event_props, 'duration') as duration
      FROM
        gitlab_project_74823.snowplow_events
      WHERE
        (
          custom_event_name like 'Finish %%'
          or custom_event_name like 'Failed %%'
        )
        AND collector_tstamp >= date_trunc('week', date_add(WEEK, -14, now()))
        AND regexp_replace(
          custom_event_name,
          '(Finish|Failed) (rake [^ ]+|[^ ]+)?.*',
          '\\2'
        ) = '%(command)s'
    )
  GROUP BY time
  ORDER BY time ASC
|||;

local successRateQuery = |||
  SELECT
    date_trunc('week', collector_tstamp) as time,
    round(sum(success) / count(*), 3) as success_rate
  FROM
    (
      SELECT
        collector_tstamp,
        if(custom_event_name like 'Finish %%', 1.0, 0.0) as success
      FROM
        gitlab_project_74823.snowplow_events
      WHERE
        (
          custom_event_name like 'Finish %%'
          or custom_event_name like 'Failed %%'
        )
        AND collector_tstamp >= date_trunc('week', date_add(WEEK, -14, now()))
        AND regexp_replace(
          custom_event_name,
          '(Finish|Failed) (rake [^ ]+|[^ ]+)?.*',
          '\\2'
        ) = '%(command)s'
    )
  GROUP BY time
|||;

local versionManagerQuery = |||
  SELECT
    date_trunc('week', collector_tstamp) as time,
    coalesce(
      nullif(
        JSONExtractString(custom_event_props, 'version_manager'),
        ''
      ),
      'notReported'
    ) as version_manager,
    count(distinct user_id) as userCount
  FROM
    gitlab_project_74823.snowplow_events
  WHERE
    collector_tstamp >= date_trunc('week', date_sub(now(), interval 14 week))
  GROUP BY time, version_manager
  ORDER BY time ASC, userCount DESC;
|||;

local deviceTypesQuery = |||
  WITH total_count as (
    SELECT
      date_trunc('week', collector_tstamp) as time,
      count(*) as total_event_count
    FROM
      gitlab_project_74823.snowplow_events
    WHERE
      collector_tstamp >= date_trunc('week', date_sub(now(), interval 14 week))
    GROUP BY 1
  ), platform_archs as (
    SELECT
      date_trunc('week', collector_tstamp) as time,
      visitParamExtractString (custom_event_props, 'platform') as platform,
      visitParamExtractString (custom_event_props, 'architecture') as architecture,
      count(*) as count
    FROM
      gitlab_project_74823.snowplow_events
    WHERE
      collector_tstamp >= date_trunc('week', date_sub(now(), interval 14 week))
      AND platform != 'native'
    GROUP BY 1, 2, 3
    ORDER BY 1 ASC
  )
  SELECT
    time,
    concat(
      platform,
      if (
        length(architecture) > 0,
        concat('-', architecture),
        ''
      )
    ) as device_type,
    round(100 * sum(count) / max(total_event_count), 2) as rate
  FROM
    platform_archs
    join total_count on total_count.time = platform_archs.time
  GROUP BY time, 2
  ORDER BY 1 ASC
|||;

local rspecSetupDurationQuery = common.makeDurationQuery('rspec_setup_duration');

local rspecSetupDurationByStepQuery = common.makeDurationByStepQuery('rspec_setup_duration');

local commandRow(cmd, y) = {
  collapsed: true,
  gridPos: { h: 1, w: 24, x: 0, y: y },
  title: cmd + ' command',
  type: 'row',
  panels: [
    common.makeDurationPanel(durationQuery % { command: cmd }),
    common.makeSuccessRatePanel(successRateQuery % { command: cmd }),
  ],
};

local commands = [
  'update',
  'reconfigure',
  'doctor',
  'cells',
  'cleanup',
  'debug-info',
  'diff-config',
  'install',
  'kill',
  'pristine',
  'report',
  'reset-data',
  'restart',
  'send-telemetry',
  'setup-workspace',
  'start',
  'status',
  'stop',
  'switch',
];

local hardwareDemographicsRow(y) = {
  collapsed: true,
  gridPos: { h: 1, w: 24, x: 0, y: y },
  title: 'Hardware demographics',
  type: 'row',
  panels: [
    common.makeDurationPanel(versionManagerQuery) + {
      title: 'Version manager',
      gridPos: { h: 8, w: 12, x: 0, y: 2 },
      fieldConfig+: {
        defaults+: { unit: 'short' },
        overrides+: [
          {
            matcher: { id: 'byRegexp', options: '.*' },
            properties: [
              {
                id: 'displayName',
                value: '${__field.labels.version_manager}',
              },
            ],
          },
        ],
      },
    },
    common.makeDurationPanel(deviceTypesQuery) + {
      title: 'Device types',
      gridPos: { h: 8, w: 12, x: 12, y: 2 },
      fieldConfig+: {
        defaults+: { unit: 'short' },
        overrides+: [
          {
            matcher: { id: 'byRegexp', options: '.*' },
            properties: [
              {
                id: 'displayName',
                value: '${__field.labels.device_type}',
              },
            ],
          },
        ],
      },
    },
  ],
};

local rspecSetupRow(y) =
  layout.titleRowWithPanels(
    'RSpec setup duration (gitlab-org/gitlab)',
    [
      common.makeDurationPanel(rspecSetupDurationQuery) + {
        title: 'RSpec setup duration',
        gridPos: { h: 8, w: 12, x: 0, y: 2 },
        fieldConfig+: {
          defaults+: { unit: 's' },
        },
      },
      common.makeDurationPanel(rspecSetupDurationByStepQuery) + {
        title: 'RSpec setup duration breakdown',
        gridPos: { h: 8, w: 12, x: 12, y: 2 },
        fieldConfig+: {
          defaults+: { unit: 's' },
        },
      },
    ],
    true,
    y
  );

local dashboard = basic.dashboard(
  'GDK',
  tags=['gdk'],
  includeEnvironmentTemplate=false,
  includeStandardEnvironmentAnnotations=false,
  defaultDatasource='GitLab Development Kit ClickHouse'
).addPanels(
  std.flattenArrays([
    [commandRow(commands[i], i) for i in std.range(0, std.length(commands) - 1)],
    [hardwareDemographicsRow(std.length(commands))],
    rspecSetupRow(std.length(commands) + 1),
  ])
) + {
  time: {
    from: 'now-14w',
    to: 'now',
  },
  refresh: '1h',
};

// Override to remove all template variables
(dashboard {
   templating: { list: [] },
 }).trailer()
