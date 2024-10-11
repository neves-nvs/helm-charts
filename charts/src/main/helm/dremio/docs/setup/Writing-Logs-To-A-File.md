TODO: DX-93345: Update this README to reflect the new structure & process of the charts.

# Writing Logs to a File

By default, logs are written to `stdout` and to `/opt/dremio/log` simultaneously. To disable logging
to files and only log to `stdout`, set `writeLogsToFile`to `false`.

For more configuration information, see the [Values Reference](Writing-Logs-To-A-File.md) documentation.

***Important Note:*** Upgrading an existing Dremio deployment can potentially be a destructive change since enabling this feature
requires an uninstall/install instead of a typical `helm upgrade`. Prior to enabling this feature, switch the cluster into
[Dremio Admin Mode](https://github.com/dremio/dremio-cloud-tools/blob/master/charts/dremio_v2/docs/administration/Dremio-Administration.md) and
perform a [back-up](https://docs.dremio.com/current/admin/cli/backup/).

To upgrade an existing deployment to write logs to files:
```bash
$ helm uninstall <release-name>
$ helm install <release-name> dremio_v2 -f values.yaml
```
