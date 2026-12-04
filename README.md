# VeighNa IoTDB Storage

English | [中文](README_ZH.md)

A VeighNa (vn.py) database adapter that keeps bar and tick history in Apache
IoTDB over the native RPC interface of the `apache-iotdb` Python client. Select
the Tree or Table data model with `database.iotdb.model`.

[![CI](https://github.com/iotdb-ecosystem/vnpy-iotdb-storage/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/iotdb-ecosystem/vnpy-iotdb-storage/actions/workflows/ci.yml)

## What it does

- Registers as the `iotdb` database adapter and implements VeighNa's
  `BaseDatabase` for bars and ticks.
- Writes `Tablet` batches of at most 1000 rows into one device per series:
  `<database>.bars.s<symbol>.s<exchange>.s<interval>` for bars and
  `<database>.ticks.s<symbol>.s<exchange>` for ticks. Identifier components
  are base32-encoded into path-safe segments and decoded again for overviews.
- In Table mode, stores bars and ticks in relational tables with symbol,
  exchange and interval tags, typed fields, and timestamp-based queries.
- Loads bars and ticks with inclusive time bounds and derives overviews (count
  plus start and end time) from the stored timeseries.
- Counts the points, deletes the device range, and closes the pool on demand.

## Compatibility

| Component | Supported |
| --- | --- |
| Apache IoTDB server | 2.0.x, Tree or Table model, `timestamp_precision=ms` |
| Data model | Tree devices or Table-model relational tables |
| Protocol | Native Thrift RPC on port `6667` |
| Python | 3.10 and 3.12 (both run in CI) |
| VeighNa | 4.x `vnpy.trader.database` interface |

`apache-iotdb>=2.0.4,<3.0` is the adapter's only runtime dependency; VeighNa
itself is required to use it and to run the tests.

## Build

Requires Python 3.10 or newer and access to PyPI.

```sh
git clone https://github.com/iotdb-ecosystem/vnpy-iotdb-storage.git
cd vnpy-iotdb-storage
python -m venv .venv
. .venv/bin/activate
python -m pip install -e ".[test]"
```

The `test` extra adds `vnpy>=4.0` and `pytest>=8`. VeighNa pulls `pyside6` and
`ta-lib`, which ship wheels, so no compiler is needed. Not on PyPI: use a clone.

## Test

```sh
python -m pip install -e ".[test]"
python -m pytest -q
```

CI runs exactly that command on both Python versions. The suite is offline:
`tests/conftest.py` points VeighNa's settings at a temporary directory and pins
`database.timezone` to `Asia/Shanghai`; the adapter tests replace the session
pool and `Tablet` with fakes.
Not run in CI, because it needs a server:
`tests/test_iotdb_database.py::test_live_market_data` writes, reads, lists and
deletes real market data; it is skipped unless `IOTDB_TEST_PORT`,
`IOTDB_TEST_USER` and `IOTDB_TEST_PASSWORD` are set.

## Configuration

The adapter reads VeighNa's global settings (`vt_setting.json` in the working
directory, or the Trader UI). Restart Trader after editing them.

| Setting | Meaning | Example |
| --- | --- | --- |
| `database.name` | Adapter module name | `iotdb` |
| `database.host` | IoTDB RPC host | `127.0.0.1` |
| `database.port` | IoTDB RPC port | `6667` |
| `database.database` | Tree path (`name` or `root.name`) or Table database name | `vnpy` |
| `database.iotdb.model` | Data model: `tree` (default) or `table` | `tree` |
| `database.user` | IoTDB user | `root` |
| `database.password` | IoTDB password | `root` |
| `database.timezone` | Timezone for naive datetimes | `Asia/Shanghai` |
| `database.iotdb.*` | `pool_size`, `wait_timeout_ms`, `query_timeout_ms` | `5`, `30000`, `30000` |

```json
{
  "database.name": "iotdb",
  "database.host": "127.0.0.1",
  "database.port": 6667,
  "database.database": "vnpy",
  "database.iotdb.model": "tree",
  "database.user": "root",
  "database.password": "root",
  "database.timezone": "Asia/Shanghai"
}
```

## Usage

```python
from vnpy_iotdb import Database

db = Database()  # reads the settings above, creates root.vnpy if needed
db.save_bar_data([bar])
bars = db.load_bar_data(bar.symbol, bar.exchange, bar.interval, start, end)
db.close()
```

With `database.name` set to `iotdb`, the VeighNa data manager and CTA engine
use the adapter directly.

## Project status

Independent project. Maintained here; contributions and adoption inquiries are
welcome.

## License

Apache-2.0 - see [LICENSE](LICENSE). Derived from the vn.py project (MIT,
Copyright (c) 2021-present, Xiaoyou Chen); see [NOTICE](NOTICE).
