---
description: 如何构建和运行 Todo 项目
---

# 构建与运行流程

## 开发环境运行

### 方式一：直接打开（最简单）
1. 在文件管理器中找到 `src/index.html`
2. 双击用浏览器打开即可

### 方式二：使用本地服务器（推荐）
1. 进入项目目录
   ```bash
   cd /Users/pantasia/Documents/AI/ToDo_vibe
   ```

2. 启动本地服务器（任选一种）
   ```bash
   # 使用 Python（Mac 自带）
   python3 -m http.server 3000 --directory src
   
   # 或使用 Node.js（如已安装）
   npx serve src -p 3000
   ```

3. 访问 http://localhost:3000

## 开发调试
- 使用 Chrome/Safari 的开发者工具（F12 或 Cmd+Option+I）
- 查看 Console 面板排查 JavaScript 错误
- 使用 Elements 面板调试 CSS 样式

## 注意事项
- 修改代码后刷新浏览器即可看到效果
- LocalStorage 数据可在开发者工具的 Application 面板查看
