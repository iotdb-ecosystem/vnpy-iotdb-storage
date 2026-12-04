# VeighNa IoTDB 存储适配器

[English](README.md) | 中文

一个 VeighNa（vn.py）数据库适配器，通过 `apache-iotdb` Python 客户端的原生 RPC
接口保存 K 线与 Tick 历史数据。可通过 `database.iotdb.model` 选择 Tree 或 Table 数据模型。

[![CI](https://github.com/iotdb-ecosystem/vnpy-iotdb-storage/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/iotdb-ecosystem/vnpy-iotdb-storage/actions/workflows/ci.yml)

## 功能

- 注册为 `iotdb` 数据库适配器，为 K 线与 Tick 实现 VeighNa 的 `BaseDatabase`。
- 以每批最多 1000 行的 `Tablet` 写入，每条序列对应一个设备：K 线写入
  `<database>.bars.s<symbol>.s<exchange>.s<interval>`，Tick 写入
  `<database>.ticks.s<symbol>.s<exchange>`。标识分量会做 base32 编码，转换为
  合法的路径片段，并在生成概览时解码还原。
- Table 模式将 K 线与 Tick 存储在关系表中，以品种、交易所和周期作为标签列，
  使用类型化数据列和时间列进行查询。
- 使用闭区间时间范围读取 K 线与 Tick，并根据已存储的时间序列计算概览
  （点数以及起止时间）。
- 先统计点数，再删除设备范围；`close()` 关闭会话池。

## 兼容性

| 组件 | 支持情况 |
| --- | --- |
| Apache IoTDB 服务端 | 2.0.x，Tree 或 Table 模型，`timestamp_precision=ms` |
| 数据模型 | Tree 设备或 Table 关系表 |
| 协议 | 端口 `6667` 上的原生 Thrift RPC |
| Python | 3.10 和 3.12（两者均在 CI 中运行） |
| VeighNa | 4.x `vnpy.trader.database` 接口 |

`apache-iotdb>=2.0.4,<3.0` 是适配器唯一的运行时依赖；使用适配器以及运行测试都需要
VeighNa 本身。

## 构建

需要 Python 3.10 或更高版本，以及可访问 PyPI 的网络。

```sh
git clone https://github.com/iotdb-ecosystem/vnpy-iotdb-storage.git
cd vnpy-iotdb-storage
python -m venv .venv
. .venv/bin/activate
python -m pip install -e ".[test]"
```

`test` extra 会安装 `vnpy>=4.0` 和 `pytest>=8`。VeighNa 会引入 `pyside6` 和
`ta-lib`，两者都提供 wheel，无需编译器。本项目未发布到 PyPI：请从克隆的仓库安装。

## 测试

```sh
python -m pip install -e ".[test]"
python -m pytest -q
```

CI 在两种 Python 版本上运行的就是这条命令。测试完全离线：`tests/conftest.py`
把 VeighNa 的配置指向临时目录，并把 `database.timezone` 固定为 `Asia/Shanghai`；
适配器测试则用假对象替换会话池和 `Tablet`。
以下测试需要真实服务端，因此不在 CI 中运行：
`tests/test_iotdb_database.py::test_live_market_data` 会写入、读取、列出并删除真实
行情数据；只有设置了 `IOTDB_TEST_PORT`、`IOTDB_TEST_USER` 和
`IOTDB_TEST_PASSWORD` 时才会执行。

## 配置

适配器读取 VeighNa 的全局配置（工作目录下的 `vt_setting.json`，或 Trader 界面）。
修改后请重启 Trader。

| 配置项 | 含义 | 示例 |
| --- | --- | --- |
| `database.name` | 适配器模块名 | `iotdb` |
| `database.host` | IoTDB RPC 主机 | `127.0.0.1` |
| `database.port` | IoTDB RPC 端口 | `6667` |
| `database.database` | Tree 路径（`name` 或 `root.name`）或 Table 数据库名 | `vnpy` |
| `database.iotdb.model` | 数据模型：`tree`（默认）或 `table` | `tree` |
| `database.user` | IoTDB 用户名 | `root` |
| `database.password` | IoTDB 密码 | `root` |
| `database.timezone` | 无时区 datetime 使用的时区 | `Asia/Shanghai` |
| `database.iotdb.*` | `pool_size`、`wait_timeout_ms`、`query_timeout_ms` | `5`、`30000`、`30000` |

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

## 用法

```python
from vnpy_iotdb import Database

db = Database()  # 读取上面的配置，必要时创建 root.vnpy
db.save_bar_data([bar])
bars = db.load_bar_data(bar.symbol, bar.exchange, bar.interval, start, end)
db.close()
```

把 `database.name` 设为 `iotdb` 后，VeighNa 的数据管理器和 CTA 引擎会直接使用该
适配器。

## 项目状态

独立项目。在此维护；欢迎贡献与商谈采用事宜。

## 许可证

Apache-2.0，详见 [LICENSE](LICENSE)。本项目源自 vn.py 项目（MIT，Copyright (c)
2021-present, Xiaoyou Chen），详见 [NOTICE](NOTICE)。
