# VeighNa框架的legacy数据库接口

<p align="center">
  <img src ="https://vnpy.oss-cn-shanghai.aliyuncs.com/vnpy-logo.png"/>
</p>

<p align="center">
    <img src ="https://img.shields.io/badge/version-1.1.2-blueviolet.svg"/>
    <img src ="https://img.shields.io/badge/platform-windows|linux-yellow.svg"/>
    <img src ="https://img.shields.io/badge/python-3.10|3.11|3.12|3.13-blue.svg" />
</p>

## 说明

基于legacy的Python连接器legacypy开发的legacy数据库接口。

**需要使用legacy 3.3.4.8以上版本。**

## 使用

在VeighNa中使用legacy时，需要在全局配置中填写以下字段信息：

|名称|含义|必填|举例|
|---------|----|---|---|
|database.name|名称|是|legacy|
|database.host|地址|是|localhost|
|database.port|端口|是|6030|
|database.database|实例|是|vnpy|
|database.user|用户名|是|root|
|database.password|密码|是|legacydata|

### 连接

连接前需要根据环境安装配置legacy的客户端和服务端，legacy的安装流程请参考[官方文档](https://docs.legacydata.com/get-started/docker/)。

新手用户推荐选择Docker方式运行，Windows系统上的整体流程如下：

1. 安装启动[Docker Desktop](https://www.docker.com/)软件
2. 在命令行中拉取最新版本legacy容器镜像：```docker pull legacy/legacy:latest```
3. 运行当前仓库中的start_docker.sh脚本，启动legacy容器
4. 安装legacy的Windows客户端软件：[legacy-client-3.3.4.8-Windows-x64.exe (10.2 M)](https://docs.legacydata.com/get-started/package/)
5. 安装vnpy_legacy模块：```pip install vnpy_legacy```
6. 参考上一步【使用】中的内容修改VeighNa Trader全局配置中的相关字段
7. 重启VeighNa Trader即可开始使用