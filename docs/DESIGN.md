# moonerfa 设计说明

这份文档解释 moonerfa 是怎么做出来的、为什么这样做，以及每个结论由什么验证。
以仓库内容为准；数字会随代码变化，最新进度看 `PORTING.md`。

## 1. 分层

```
src/            ERFA 核心：247 个函数，按主题分文件，API 与 C 一一对应
src/astro/      Astropy 风格高层 API：Time、SkyCoord、EarthLocation
src/sky/        星空演示的计算，导出为 JS 函数 sky_json
src/examples/   可运行示例（CI 每次运行）
demo/           静态网页，只负责绘图
tools/          所有生成器：测试、参考值、系数表、文件头、进度表
upstream/       上游声明、许可证、从 erfa.h 解析出的签名表
```

核心层不依赖高层；高层只调用核心层公开函数；演示只调用前两层。没有 FFI，没有 C 代码。

## 2. 从 C 到 MoonBit 的翻译规则

- 函数名去掉 `era` 前缀并小写（`eraCal2jd` → `cal2jd`），文档注释写原名 `(eraCal2jd)`。
  进度表、测试同步和文件头脚本都靠这个标记识别函数。
- 数组输出（3 维向量 p、2×3 的 pv、3×3 矩阵 r）保持为调用方分配的 `FixedArray`，原地写入，
  允许与输入别名，和 C 一致；标量输出指针变成返回值，排在 C 返回值之后。
- 状态码完全照搬 ERFA，包括"有警告但仍给出结果"的情况。
- 求和顺序与括号与 C 保持一致，避免浮点结果因结合律改变。
- 大系数表（章动、CIO、星历等）不手抄：`tools/gen_*_tables.py` 从 C 源抽取生成 `*_table.mbt`。

## 3. 验证分三层

1. **官方测试**：`src/t_erfa_wbtest.mbt` 由 `tools/sync_tests.py` 从 ERFA 自带的
   `t_erfa_c.c` 逐条翻译生成，期望值和容差原样复制，247 个函数全部覆盖。
   CI 会重新生成并 `git diff`，证明文件没有被手改。
2. **随机交叉验证**：官方测试每个函数只测一个点。`src/ref_wbtest.mbt`
   由 `tools/gen_ref.py` 用 pyerfa（同一份 ERFA 2.0.1 C 库）对 74 个以日期为输入的函数
   各取 100 个随机点，检查所有标量、向量、矩阵输出，容差 1e-11（理由写在脚本里：
   基本参数在 ±4 世纪时中间量很大，C 构建的 FMA 收缩会造成几个 ulp 的差别）。
3. **高层对 Astropy**：`src/astro/astropy_ref_wbtest.mbt` 由 `tools/gen_astropy_ref.py`
   用 Astropy 8.0.3 生成，CI 不需要 Python。容差：时间 1 ns；ICRS/FK5/银道旋转 1e-13 rad；
   地平坐标 1e-11 rad；涉及 FK4 的 SkyCoord 用例 1e-8 rad（见第 4 节）。

CI 在 Ubuntu、macOS（Apple 芯片）、Windows 上跑 wasm、wasm-gc、js、native 四个后端。

## 4. 精度承诺与已知差异

- 只承诺"在给定容差内与 ERFA / Astropy 一致"，不承诺逐位一致：`sin`、`atan2` 等
  来自各后端的数学库，C 版 ERFA 本身在不同编译选项下末位也会不同。
- FK4：moonerfa 使用 ERFA 自己的 `fk45z` / `fk54z`；Astropy 的 FK4 走另一套公式
  （B 矩阵加 E 项迭代），两者实测最大相差约 1.5 mas，所以这部分按 2 mas 核对。
- FK5 不同历元之间的岁差与 Astropy 相同，用 IAU 2006（`bp06`）。
- UT1−UTC 与极移由调用方提供，默认 0（Astropy 从 IERS 表读取，这里不联网下载）。
- 星空演示：UT1−UTC、极移取 0，不计大气折射；与 Astropy 比，太阳、行星、天狼星 1″ 内，
  月亮 15″ 内（`moon98` 本身的精度限制），由 `src/sky/sky_wbtest.mbt` 检查。
- 闰秒表为 ERFA 2.0.1 内置表，IERS 发布新闰秒时需要更新。

## 5. 许可与来源

- BSD-3-Clause，与 ERFA 相同。`src/` 下每个派生文件开头都有上游源文件声明全文，
  由 `tools/headers.py` 生成，CI 用 `--check` 保证不缺。
- 所有上游声明、参考数据来源（pyerfa、Astropy、BSC5 星表）列在 `NOTICE`。
- 不使用 SOFA/IAU 名义，函数名不用 `iau`/`sofa` 前缀。

## 6. AI 辅助说明

开发中使用了 AI 辅助翻译和编写生成脚本。正确性不依赖 AI 的判断：每个函数都必须通过
官方测试、随机交叉验证或 Astropy 基准，生成的文件可以用仓库里的脚本重新生成并比对。
