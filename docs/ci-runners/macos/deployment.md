# macOS runner fleet deployments

Generally, we follow the standard runner [blue/green deployment process](../linux/blue-green-deployment.md).

However, given the nature of [dedicated hosts](./dedicated_hosts.md) and potential capacity issues we try to do so in periods of lower utilization. Peak utilization seems to be EMEA day-time.

View the current job and historic utlization on the [CI runners dashboard](https://dashboards.gitlab.net/d/ci-runners-deployment/ci-runners3a-deployment-overview?orgId=1&from=now-12h%2Fm&to=now%2Fm&timezone=utc&var-PROMETHEUS_DS=mimir-gitlab-gprd&var-environment=gprd&var-stage=main&var-type=ci-runners&var-shard=saas-macos-medium-m1&var-shard=saas-macos-large-m2pro&var-runner_job_failure_reason=$__all&var-project_jobs_running=$__all).

Further, given we maintain a number of components for macOS (host image, job images, nesting etc), it is sensible to test any changes in our staging shard `saas-macos-staging` first. Once this is deployed to, test pipelines can be run [in the saas-macos-staging test project](https://gitlab.com/gitlab-org/ci-cd/tests/saas-runners-tests/macos-platform/saas-macos-staging-basic-test/-/pipelines).

## macOS shard differences

### `saas-macos-medium-m1`

Like `saas-macos-staging`, this shard uses `mac2.metal` dedicated hosts which are spread across
all the availability zones that the AWS account has access to.

While these machines certainly don't have the high quota availability of linux VMs, they are
generally easily acquired. Therefore we can perform a blue/green switch without worrying too much
about capacity, assuming we're not at peak demand.

### `saas-macos-large-m2pro`

The `mac2-m2pro.metal` dedicated hosts have a scarce supply in `us-east-1`.

Therefore, instead of releasing unused dedicated hosts (after 24h), we hold onto the hosts
without instances running on them.

In this configuration the deployments (blue/green) share two availability zones which in turn
allow sharing of the free dedicated hosts.

Before starting a deployment it's recommended to log into the m2pro AWS account and verify
that each availability zone has a few (2 at least) hosts free to be used immediately.

More context is available in [the m2pro capacity limitations epic](https://gitlab.com/groups/gitlab-org/ci-cd/shared-runners/-/epics/26)
if necessary.
