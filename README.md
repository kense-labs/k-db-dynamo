# k-db-dynamo

K0649 · 托管键值数据库 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

DynamoDB GetItem 读容量单元(RCU)计量器，区分强一致(1 RCU/4KB)与最终一致(半价)，超额限流保留 request_id。

## 架构与安装

根门面 [`db_dynamo.k`](db_dynamo.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import db_dynamo;`：

```sh
k add kense-labs/k-db-dynamo --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](db_dynamo.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：强一致 0..1、剩余 RCU 配额 0..4、键存在与条目大小 1..12KB 共 48 组读取。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
