# 个人记账应用设计方案

## 项目概述

### 目标
开发一个简单快速的个人记账应用，主要用于记录餐饮和购物消费。

### 核心需求
- 快速记账：点击按钮 → 选择类别 → 输入金额
- 只记录两类：餐饮和购物
- 显示消费统计和历史记录

## 设计方案

### 1. 整体架构

```
flutter_proj/
├── lib/
│   ├── main.dart              # 主入口
│   ├── models/
│   │   └── transaction.dart    # 交易记录模型
│   ├── screens/
│   │   ├── home_screen.dart    # 主界面
│   │   └── add_transaction_screen.dart  # 添加记录界面
│   ├── widgets/
│   │   ├── transaction_card.dart   # 交易记录卡片
│   │   ├── category_selector.dart  # 类别选择器
│   │   └── pie_chart.dart         # 环形图组件
│   ├── services/
│   │   └── transaction_service.dart # 数据服务
│   └── utils/
│       └── date_formatter.dart     # 日期格式化
└── test/
```

### 2. 主界面设计

**HomeScreen 组件结构：**
```
┌─────────────────────────────────────┐
│ 今日消费统计                         │
│ 餐饮: ¥25.50  购物: ¥120.00        │
│ ┌─────────────────────────────────┐ │
│ │        环形图显示占比            │ │
│ │                                 │ │
│ └─────────────────────────────────┘ │
│                                     │
│      [记账] 大按钮                   │
│                                     │
│ 今日消费: ¥145.50                    │
│                                     │
│ ┌─────────────┐ ┌─────────────┐     │
│ │  09:30      │ │  14:20      │     │
│ │ 餐饮 ¥25.50 │ │ 购物 ¥45.00 │     │
│ └─────────────┘ └─────────────┘     │
│ ┌─────────────┐ ┌─────────────┐     │
│ │  昨日       │ │  昨日       │     │
│ │ 餐饮 ¥30.00 │ │ 购物 ¥75.00 │     │
│ └─────────────┘ └─────────────┘     │
└─────────────────────────────────────┘
```

### 3. 添加记录流程

**AddTransactionScreen：**
- 点击主界面记账按钮
- 弹出类别选择（餐饮/购物）
- 输入金额
- 保存，自动返回主界面

### 4. 数据模型

```dart
class Transaction {
  final String id;
  final double amount;
  final String category; // '餐饮' 或 '购物'
  final DateTime date;
  String? note;

  Transaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });
}
```

### 5. 技术选型

- **图表库**: fl_chart - 轻量级，性能好
- **状态管理**: Provider - 简单易用
- **本地存储**: shared_preferences - 键值对存储
- **日期处理**: intl 包

### 6. 核心功能

1. **快速记账**
2. **数据统计**（环形图）
3. **历史记录展示**
4. **数据持久化**

### 7. 错误处理

- 金额输入验证
- 空值处理
- 存储失败提示

### 8. 用户体验优化

- 大按钮设计
- 按钮动画反馈
- 快捷金额选择
- 日期分组显示

## 待实现清单

- [ ] 添加 fl_chart 依赖
- [ ] 创建 Transaction 模型
- [ ] 实现 TransactionService
- [ ] 开发 HomeScreen
- [ ] 开发 AddTransactionScreen
- [ ] 创建环形图组件
- [ ] 实现数据持久化
- [ ] 添加错误处理
- [ ] 优化用户体验

## 评估标准

- 记账操作不超过3步
- 界面响应快速
- 数据统计准确
- 历史记录清晰可读