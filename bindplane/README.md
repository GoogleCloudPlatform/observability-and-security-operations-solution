# Bindplane Agent Installation / Config Notes

https://cloud.google.com/chronicle/docs/ingestion/use-bindplane-agent#deb_installation

The collector's config file can be found at
`/opt/observiq-otel-collector/config.yaml`

To view logs from the collector, run:

```bash
sudo tail -F /opt/observiq-otel-collector/log/collector.log
```

For more information on configuring the collector, see the docs:
https://github.com/observIQ/bindplane-otel-collector/tree/main#observiq-opentelemetry-collector

To stop the observiq-otel-collector service, run:

```bash
sudo systemctl stop observiq-otel-collector
```

To start the observiq-otel-collector service, run:

```bash
sudo systemctl start observiq-otel-collector
```

To restart the observiq-otel-collector service, run:

```bash
sudo systemctl restart observiq-otel-collector
```

To enable the service on startup, run:

```bash
sudo systemctl enable observiq-otel-collector
```

## Note on Bindplane -> SecOps

The example config contains reference to a JSON security key -- unlike the
googlecloud exporter, the chronicle exporter requires a security key. This is
true whether or not the collector is running on VM in GCP and can be seen as a
disadvantage of using Bindplane to send to SecOps from GCP.

https://bindplane.com/docs/resources/destinations/secops

## Note on Cloud Logging -> SecOps

Logs ingested into SecOps from Cloud Logging via PubSub or Cloud Storage (i.e.
non-native ingestion) will typically be structured logs. In this format, the
original log payload will typically be encapsulated in either the `jsonPayload`
or `textPayload` fields within the structured log message. This is important to
keep in mind when configuring SecOps parsers.

Because SecOps parsers are typically configured to parse the raw log payload by
default, you may need to adjust your parsers to account for this encapsulation.
You may choose one of several methods to do this, including:

-   Modifying the parser to extract the original log payload from the
    `jsonPayload` or `textPayload` field.
-   Using a parser extension/customization to extract fields directly from
    `jsonPayload` or `textPayload`.

To use a preprocessing stage, you may find the following SecOps `grok` parser
code helpful, which unpacks the `jsonPayload` field into the base log message so
that it can be parsed as normal:

```sh
grok {
  match => {
    "message" => [
      ".*?jsonPayload\":(?P<message>.*?),\"logName"
    ]
  }
  overwrite => [
    "message"
  ]
}
```

Note that the above `grok` parser code is an example and may need to be adjusted
to fit your specific use case, depending on the content and structure of the log
messages.
