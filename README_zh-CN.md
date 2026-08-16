# 4D-NDTD 图像加密算法——论文复现项目

本项目是论文 **《Lightweight Image Encryption Algorithm Using 4D-NDS: Compound Dynamic Diffusion and Single-Round Efficiency》**（IEEE Access, 2025，DOI: `10.1109/ACCESS.2025.3560686`）的 MATLAB 复现与实验整理版本。

> **复现状态说明：** 本次任务实际提供的材料中只有论文 PDF，**未提供原始源代码、实验脚本、基准图像、`.mat` 结果文件或历史仓库**。因此，本仓库中的可执行代码均属于**依据论文公式、流程图、图表和实验描述重新构建的论文复现实现**，而不是对作者原始仓库进行清理后的版本。对于论文中无法直接执行、存在排版疑点或缺少逆过程定义的部分，本项目将兼容处理集中记录并明确标注，不把推测伪装成原始代码。

English documentation: [README.md](README.md)

## 项目简介

论文提出了一种面向灰度图像的轻量级加密架构，主要包括：四维非退化离散超混沌系统（4D-NDS）、基于 SHA-256 的明文相关参数扰动（PLCS）、动态行列置乱、单轮复合动态扩散，以及最终的 XOR 混淆。

按照论文 Figure 2，本文复现的加密流程为：

```text
明文图像
  ├─ SHA-256 -> PLCS -> 调整后的 4D-NDS 参数
  │                    └─ x1, x2, x3, x4 混沌序列
  │                        └─ Kpr, Kpc, Kd1, Kd2, Da, Db, Dc, Dd, Kc
  └─ 动态置乱                         Eq. (10)-(11)
      └─ 动态按位扩散                 Eq. (12)-(14)
          └─ 动态行列模扩散           Eq. (15)-(18)
              └─ 轻量 XOR 混淆        Eq. (19)
                  └─ 密文图像
```

论文将整体结构概括为 **permutation → diffusion → diffusion → confusion（置乱 → 扩散 → 扩散 → 混淆）**。

### 重要范围说明：本论文算法不包含 DNA 模块

论文所提出的 4D-NDTD 方法**没有使用 DNA 编码或 DNA 运算**。DNA 技术只出现在相关工作中对其他图像加密算法的介绍。为了避免脱离论文内容凭空扩展，本项目不会为了“模块完整”而新增 DNA 加密流程。

## 论文信息

- **题目：** Lightweight Image Encryption Algorithm Using 4D-NDS: Compound Dynamic Diffusion and Single-Round Efficiency
- **作者：** Yunlong Liao, Yiting Lin, Qiutong Li, Zheng Xing, Xiaochen Yuan
- **期刊：** IEEE Access, Volume 13, 2025
- **DOI：** `10.1109/ACCESS.2025.3560686`
- **论文文件：** `paper/Lightweight_Image_Encryption_Algorithm_Using_4D-NDS_Compound_Dynamic_Diffusion_and_Single-Round_Efficiency.pdf`
- **论文本身声明的许可证：** Creative Commons Attribution 4.0

## 项目目录

```text
4D-NDTD-reproduction/
├── README.md                       # 英文说明
├── README_zh-CN.md                 # 中文说明
├── LICENSE                         # 复现源代码使用 Apache-2.0
├── CITATION.cff                    # 引用信息
├── CONTRIBUTING.md
├── SECURITY.md
├── CHANGELOG.md
├── setup.m                         # 将仓库目录加入当前 MATLAB 路径
├── run_tests.m                     # 基础回归测试入口
├── config/
│   └── default_config.m            # 论文参数与显式复现假设
├── src/
│   ├── chaos/                      # 4D-NDS、PLCS、密钥材料、混沌分析
│   ├── cipher/                     # 置乱、扩散、XOR、加密/解密
│   ├── analysis/                   # 熵、相关性、NPCR/UACI、攻击辅助函数
│   └── util/                       # SHA-256、字节转换、图像辅助函数
├── examples/
│   ├── run_round_trip_demo.m
│   └── run_encrypt_decrypt_file.m
├── experiments/
│   ├── reproduce_chaos_figures.m
│   ├── reproduce_security_metrics.m
│   ├── reproduce_plaintext_sensitivity.m
│   ├── reproduce_key_sensitivity.m
│   ├── reproduce_robustness.m
│   ├── benchmark_encryption.m
│   └── run_all_experiments.m
├── tests/
│   ├── test_chaos_core.m
│   ├── test_modular_arithmetic.m
│   ├── test_key_material.m
│   ├── test_known_vector.m
│   ├── test_round_trip.m
│   └── test_metrics.m
├── docs/
│   ├── PROJECT_AUDIT.md            # 原始材料审计与代码分类
│   ├── PAPER_SUMMARY.md            # 论文算法/实验摘要
│   ├── PAPER_TO_CODE.md            # 论文章节/公式 -> 代码 -> 实验映射
│   ├── IMPLEMENTATION_NOTES.md     # 所有非字面复现决策
│   └── EXPERIMENTS.md              # 详细实验复现指南
├── data/
│   ├── README.md
│   └── input/                      # 用户自行准备的测试图像（Git 忽略）
├── results/                         # 自动生成结果（Git 忽略）
│   └── README.md
└── paper/
    ├── README.md
    └── Lightweight_Image_Encryption_Algorithm_Using_4D-NDS_...pdf
```

## 论文内容—算法模块—代码文件—实验脚本映射

完整映射见 [`docs/PAPER_TO_CODE.md`](docs/PAPER_TO_CODE.md)。主要对应关系如下：

| 论文内容 | 论文位置 | 代码实现 |
|---|---|---|
| 4D-NDS 矩阵与状态方程 | Eq. (2)-(6) | `src/chaos/nds4_matrix.m`, `nds4_step.m`, `nds4_generate.m` |
| 明文相关混沌系统 PLCS | Eq. (7)-(9) | `derive_plcs_parameters.m`, `derive_plcs_from_digest.m` |
| 动态置乱 | Eq. (10)-(11) | `dynamic_permute.m`, `inverse_dynamic_permute.m` |
| `Kd1/Kd2` 与按位扩散 | Eq. (12)-(14) | `generate_key_material.m`, `dynamic_bitwise_diffuse.m` 及逆函数 |
| `Da/Db/Dc/Dd` | Eq. (15)-(16) | `generate_key_material.m` |
| 复合行列模扩散 | Eq. (17)-(18) | `row_column_diffuse.m`, `inverse_row_column_diffuse.m` |
| 最终 XOR 混淆 | Eq. (19) | `xor_confuse.m` |
| 完整加密流程 | Figure 2 / Section III | `encrypt_4d_ndtd.m`, `decrypt_4d_ndtd.m` |
| NPCR/UACI | Eq. (20) | `src/analysis/npcr_uaci.m` |
| 像素相关性 | Eq. (21) | `src/analysis/adjacent_correlation.m` |
| 信息熵 | Eq. (22) | `src/analysis/information_entropy_uint8.m` |
| 混沌动力学分析 | Figures 1, 3-5 | `experiments/reproduce_chaos_figures.m` |
| 密钥/明文敏感性 | Figures 8-9 | 对应实验脚本 |
| 裁剪/椒盐噪声鲁棒性 | Figures 10-11 | `reproduce_robustness.m` 与攻击辅助函数 |

## 核心算法说明

### 1. 4D-NDS

`src/chaos/nds4_step.m` 直接实现论文固定矩阵与有界非线性反控制器。论文用于动力学展示的基础参数为：

```matlab
x0      = [0.1; 0.2; 0.3; 0.4];
sigma   = 1.0;
epsilon = 1.0;
```

论文报告的 Lyapunov 指数约为：

```text
[1.1029, 0.9655, 0.7720, 0.4469]
```

项目中提供了解析 Jacobian 和基于 QR 累积的 Lyapunov 指数估计函数，用于独立数值验证。

### 2. 明文相关参数（PLCS）

明文首先计算 SHA-256。复现代码将摘要按 32 个字节处理，并每四个字节形成一个归一化 `n_i`，然后按照显示出来的 Eq. (9)，使用 `n1..n6` 调整四个初值以及 `sigma`、`epsilon`。

论文没有规定二维图像在 SHA-256 前的字节序列化方式。本项目明确采用 MATLAB 列优先的 `plaintext(:)`。这一选择会影响所有明文相关混沌序列，因此在文档中显式保留。

### 3. 动态置乱

论文对 `x1` 子序列执行 `sort` 后直接将结果用于 `circshift`。如果按字面使用排序后的混沌实数，它们并不是合法的 MATLAB 整数移位量。因此本项目使用 **排序索引** 作为确定性的整数移位控制，并把这一处理标为“为使论文公式可执行而做的复现兼容处理”。

### 4. 单轮复合动态扩散

第一部分使用由 `x2` 生成的 `Kd1` 与 `Kd2`。论文 Eq. (13)-(14) 的 `sum(i)` 递推存在内部不一致，而且后续位置仍打印为 `Kd2(1)`。`paper-reconstruction-v1` 使用 [`docs/IMPLEMENTATION_NOTES.md`](docs/IMPLEMENTATION_NOTES.md) 中完整说明的最小顺序化解释，并在加密时返回一个 1 字节种子，从而能够构造严格对应的逆过程。

第二部分使用 `Da`、`Db`、`Dc`、`Dd` 进行模 256 的横向与纵向扩散。`Da`/`Dc` 保留奇数值，使乘法在模 256 下可逆；Eq. (16) 中明显的变量复制/排版疑点被按对应混沌分量修正；Eq. (18) 的第二遍依赖按纵向 `i-1,j` 解释，因为打印的 `i,j-1` 与“row-column diffusion”的文字说明和索引范围均不一致，并且在 `j=1` 时会产生无效索引。

### 5. XOR 混淆

最终 `Kc` 从 `x4` 按论文的 `10^5` 缩放生成，并与复合扩散结果执行 XOR。

### 6. 解密过程

论文没有单独给出完整逆算法，也没有说明接收端如何获得与明文相关的哈希状态。`decrypt_4d_ndtd.m` 因此基于本项目已明确的正向变换推导数学逆过程。`encrypt_4d_ndtd.m` 会返回一个显式 `context`，其中包括：

- 重建 PLCS 所需的 SHA-256 摘要；
- 本项目 Eq. (13)-(14) 兼容解释需要的 1 字节扩散种子；
- 图像尺寸；
- 复现版本标识。

该 `context` 是为了保证论文复现可逆性而增加的元数据，**不是**论文定义的安全密钥容器、认证加密协议或密钥交换协议。

## 环境要求

### 推荐环境

为了尽量贴近论文环境，推荐：

- **MATLAB R2022b**（论文明确报告的版本）或兼容的较新 MATLAB；
- 支持 MATLAB 标准图像 I/O 与 Java SHA-256 的平台。

论文实验环境为 Windows 11、AMD Ryzen 7-7745HX（集成 Radeon Graphics）、16 GB RAM。功能性运行并不要求完全相同的硬件，但时间性能和有限精度数值轨迹可能不同。

核心加密与指标计算代码尽量不依赖额外 MATLAB Toolbox。GNU Octave 兼容仅作为尽力支持，本次整理环境中**没有实际运行 Octave 验证**；因此 MATLAB 仍是本项目的参考运行时。

由于算法不依赖 Python，本项目没有为了形式完整而增加无用的 `requirements.txt`、Conda 环境或 `pyproject.toml`。

## 安装

克隆/下载项目后，在 MATLAB 中执行：

```matlab
cd('/path/to/4D-NDTD-reproduction');
setup;
```

`setup.m` 只根据仓库自身位置添加相对路径，不写入全局 MATLAB path，也不存在用户机器的硬编码绝对路径。

## 快速开始

### 自包含加密—解密示例

```matlab
setup;
result = run_round_trip_demo();
```

示例会生成确定性的灰度测试图像，完成加密与解密，检查逐字节完全恢复，并输出：

```text
results/demo/plaintext.png
results/demo/ciphertext.png
results/demo/recovered.png
results/demo/decryption_context.mat
```

### 加密/解密自己的图像

```matlab
setup;
result = run_encrypt_decrypt_file( ...
    'data/input/Peppers.png', ...
    'results/peppers_demo');
```

RGB 输入只在 I/O 层转换为单通道 `uint8` 灰度图。由于论文没有定义 RGB 多通道算法，本项目不会自行扩展出颜色通道加密逻辑。

### 直接调用核心 API

```matlab
setup;
cfg = default_config();
plain = uint8(imread('data/input/example.png'));
plain = to_grayscale_uint8(plain);

[cipher, context, trace] = encrypt_4d_ndtd(plain, cfg);
recovered = decrypt_4d_ndtd(cipher, context, cfg);
assert(isequal(plain, recovered));
```

`trace` 用于审计和实验过程中的中间状态观察，不应被理解为生产接口输出。

## 输入数据准备

论文使用或比较了 Baboon、Male、Couple、Peppers、Boat 等常见灰度测试图像，但所附材料没有提供权威文件、下载地址、文件校验值或精确编码版本。因此本项目不会用“同名但字节不一致”的图片冒充原论文数据，也不会未经授权重新分发第三方图像。

请将合法获得的测试图像放在 `data/input/`，或直接把图像路径传给实验函数。详见 [`data/README.md`](data/README.md)。

如果实验函数不传入图像路径，则会使用确定性生成图像，仅用于验证软件流程。其指标**不能**被描述为对论文命名图像结果的复现。

## 实验复现

详细说明见 [`docs/EXPERIMENTS.md`](docs/EXPERIMENTS.md)。

### 统一实验入口

```matlab
setup;
summary = run_all_experiments(false);
```

`false` 使用较小的有限样本设置，以便先验证整个流程。若希望使用项目中配置的更大动力学样本：

```matlab
summary = run_all_experiments(true);
```

由于论文没有给出所有有限样本参数，上述具体采样数量属于可追踪的项目复现参数，并不宣称是作者原始脚本中的隐藏值。

### 4D-NDS 动力学实验

```matlab
results = reproduce_chaos_figures('results/chaos', false);
```

输出相图投影、Lyapunov 指数曲线、`sigma=1` 时随 `epsilon` 变化的分岔扫描，以及 Gottwald-Melbourne 0-1 测试轨迹。

### 直方图、相关性和信息熵

```matlab
results = reproduce_security_metrics( ...
    'data/input/Peppers.png', ...
    'results/peppers_metrics');
```

### 明文敏感性 / NPCR / UACI

论文将一个随机明文像素改变 1，并比较两幅密文。50 次实验可运行：

```matlab
results = reproduce_plaintext_sensitivity( ...
    'data/input/Peppers.png', ...
    'results/peppers_sensitivity', ...
    50);
```

### 密钥/初值敏感性

```matlab
results = reproduce_key_sensitivity('results/key_sensitivity');
```

该脚本对应论文 `10^-17` 初值扰动实验。

### 裁剪攻击和椒盐噪声

```matlab
results = reproduce_robustness( ...
    'data/input/Peppers.png', ...
    'results/peppers_robustness');
```

脚本包含与 Figure 10 图注相对应的 12.5%、12.5%、25% 裁剪比例，以及 Figure 11 的 1%、5%、10% 椒盐噪声。论文没有给出裁剪区域的精确像素坐标，因此本项目采用确定性的几何位置并在代码中说明。

### 本机运行时间测试

```matlab
results = benchmark_encryption(256, 3, 'results/benchmark');
```

论文给出了 MATLAB/硬件环境，但所附文章没有提供时间性能表。本脚本只报告当前机器测得的结果，不会伪造“论文运行时间”。

## 论文报告的参考结果

`src/analysis/paper_reference_values.m` 只保存论文明确给出的常数，供对照使用。实验脚本不会拿这些数值覆盖本地计算结果。

### NPCR 与 UACI

| 图像 | NPCR (%) | UACI (%) |
|---|---:|---:|
| Baboon | 99.6047 | 33.5251 |
| Male | 99.6147 | 33.4064 |
| Couple | 99.9109 | 33.4611 |

### 信息熵

| 图像 | 信息熵 (bits) |
|---|---:|
| Baboon | 7.9993 |
| Peppers | 7.9993 |
| Couple | 7.9994 |
| Boat | 7.9993 |

### 其他论文结论/数值

- Lyapunov 指数约为 `[1.1029, 0.9655, 0.7720, 0.4469]`；
- 初值敏感度声称达到 `10^-17`；
- 论文给出的密钥空间估计约为 `2^1355`；
- 论文结论称，其 512×512 图像实验的信息熵通常高于 `7.9993`。

这些是**论文参考值**。在原始基准图像字节和若干未公开实现细节缺失的情况下，不应要求本项目输出被强制调整到完全相同的数字。

## 主要参数

所有仓库级别的显式假设集中在 [`config/default_config.m`](config/default_config.m)：

| 参数 | 默认值 | 含义 |
|---|---:|---|
| `initial_state` | `[0.1;0.2;0.3;0.4]` | Eq. (6) 基础初值 |
| `sigma` | `1.0` | 反控制参数 |
| `epsilon` | `1.0` | 反控制参数 |
| `burn_in` | `1000` | 复现选择；论文没有给出加密序列的暂态长度 |
| `sequence_factor` | `4` | 为各类密钥/矩阵准备序列容量 |
| `minimum_sequence_length` | `4096` | 最小混沌样本数 |
| `zero_modulus_policy` | `'use256'` | Eq. (8) 模数为 0 时的显式保护规则 |
| `experiment_seed` | `20250415` | 实验随机采样种子，不属于密码密钥 |
| `verify_bitwise_seed` | `true` | 本项目重建按位扩散种子的内部一致性检查 |
| `reconstruction_version` | `paper-reconstruction-v1` | 固定当前所有歧义处理规则 |

修改与重建有关的字段可能改变密文，应随实验结果一并记录。

## 测试

执行：

```matlab
setup;
run_tests;
```

基础测试覆盖：

- 4D-NDS 固定矩阵与确定性状态演化；
- 模 256 下所有奇数剩余类的乘法逆；
- `Da/Dc` 奇数约束和各密钥矩阵/序列尺寸；
- 固定的 `paper-reconstruction-v1` 确定性回归向量；
- 多种图像尺寸的加密—解密严格可逆；
- 鲁棒性模式下故意损坏密文时的一致性检查行为；
- 人工构造样例下 NPCR/UACI、信息熵计算；
- 斜坡图像的相邻像素相关性基本性质。

### 当前打包版本的验证状态

本次整理所在的执行环境没有安装 MATLAB 或 GNU Octave，因此这里只进行了仓库与静态检查，**没有虚构“MATLAB 测试已全部通过”的运行记录**。其他开发者获得仓库后应首先在 MATLAB 中运行 `run_tests`。这一限制已在文档中显式说明。

## 已知限制与复现差异

1. **未提供原始源代码。** 当前所有可执行文件都是论文派生复现。
2. **Eq. (10)、Eq. (14)、Eq. (15)-(16)、Eq. (18) 存在必须解释才能执行的内容。** 所有处理见 `docs/IMPLEMENTATION_NOTES.md`。
3. **论文没有给出完整解密/密钥传输协议。** `context` 是本项目为实现可验证可逆性增加的复现机制。
4. **缺少原始基准图像精确字节。** 不能把 Table 1-3 完全一致作为无条件验收标准。
5. **论文未给出暂态长度及部分混沌分析有限样本设置。** 本项目参数均集中配置并保存。
6. **`10^-17` 初值扰动接近双精度浮点分辨率。** 精确数值行为可能受到运行时和浮点表示影响。
7. **本项目是研究复现，不是经过独立安全审计的生产密码库。** 不提供认证加密、可靠密钥交换或部署安全保证。

## “论文直接复现”与“为可运行性补充”的区分

### 直接依据论文重建

- 4D-NDS 状态方程与基础参数；
- SHA-256 明文相关参数机制；
- 动态置乱思想；
- 动态按位扩散组成要素；
- 行列模扩散结构；
- 最终 XOR 混淆；
- 论文列出的动力学、安全性指标和鲁棒性实验。

### 为可运行、可逆、可复现而增加

- 对不能直接执行的公式进行显式兼容解释；
- 对正向公式推导对应解密逆过程；
- 保存明文相关状态所需的显式 `context`；
- 为论文未给出的暂态长度/序列长度设置集中配置；
- 无外部数据也能运行的确定性 Demo 图像；
- 测试、统一实验入口、本机 benchmark、项目文档和 GitHub 开源规范文件。

完整审计见 [`docs/PROJECT_AUDIT.md`](docs/PROJECT_AUDIT.md)。

## 输出结果

生成文件统一写入 `results/`，默认由 Git 忽略，包括 PNG 图像/图表和 MATLAB `.mat` 结果结构。详见 [`results/README.md`](results/README.md)。

所有项目路径均根据当前文件所在仓库位置动态构建，不依赖个人目录或硬编码绝对路径；脚本也不会把生成结果写入核心源代码目录。

## 引用

使用算法或论文实验结论时，请优先引用原始论文：

```bibtex
@article{liao2025lightweight4dnds,
  author  = {Yunlong Liao and Yiting Lin and Qiutong Li and Zheng Xing and Xiaochen Yuan},
  title   = {Lightweight Image Encryption Algorithm Using 4D-NDS: Compound Dynamic Diffusion and Single-Round Efficiency},
  journal = {IEEE Access},
  volume  = {13},
  year    = {2025},
  doi     = {10.1109/ACCESS.2025.3560686}
}
```

若发表基于本仓库得到的实验结果，建议同时注明当前复现标识 `paper-reconstruction-v1`、配置参数与输入图像来源/校验信息，避免把论文派生实现误认为未公开的作者原始代码。

## 许可证建议

当前复现源代码以根目录 `LICENSE` 中的 **Apache License 2.0** 作为开源许可证建议；仓库所有者可根据自身版权/机构政策调整为其他兼容方案。

论文文件单独在 `paper/README.md` 中说明；论文本身声明采用 **CC BY 4.0**。第三方输入图像仍受其各自许可证约束，本仓库不重新分发这些数据。

## 版本来源说明

本开源代码受人员变动、实验室搬迁、设备损坏等多种因素影响，代码版本可能存在细微差异，代码可能为早期 Demo 版本或迭代修复过程中的中间版本，但项目对应的核心思想与实现方法保持一致。
