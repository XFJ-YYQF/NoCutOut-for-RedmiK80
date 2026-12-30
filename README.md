# K80 NoCutout

去除 Redmi K80 (HyperOS 4) 前摄挖孔避让区域和黑色填充的 Magisk 模块。

测试环境：OS4.0.0.18，覆盖后 `cmd overlay lookup` 确认挖孔路径已清空。其他机型和版本未测试。

## 安装与救砖

在 Magisk 中从本地安装后重启。KernelSU / APatch 可能需要挂载元模块。
卡开机时进安全模式，或删除 `/data/adb/modules/k80_no_cutout`。

## 原理

静态 RRO 覆盖 `config_mainBuiltInDisplayCutout` 和 `config_fillMainBuiltInDisplayCutout`。
优先级 9999（原厂 RRO 为 1000）。
