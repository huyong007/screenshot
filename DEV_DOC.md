# ScreenshotApp 开发文档

## 目标
- macOS 截屏小工具
- 功能仅包含：选区截图 + 复制到剪切板
- 支持 Apple Silicon 和 Intel

## 技术方案
- 语言：Swift
- 框架：AppKit（窗口与鼠标事件）、CoreGraphics（截屏）
- 构建：Swift Package Manager（可用 Xcode 打开 `Package.swift` 直接运行）

## 交互流程
1. 用户点击菜单栏 “Start Capture” 或使用全局快捷键 `Cmd+Q`。
2. 程序创建全屏透明遮罩（覆盖每个屏幕）。
3. 用户拖动选择区域，松开鼠标完成选择。
4. 通过 `CGWindowListCreateImage` 截取选区。
5. 将 `NSImage` 写入 `NSPasteboard.general`。
6. 截图会自动 Pin 为置顶窗口，可在菜单栏选择标注工具。

## 权限说明
首次截图可能触发“屏幕录制”权限提示：
- 系统偏好设置 → 隐私与安全性 → 屏幕录制
- 勾选当前 App 或终端（如果在终端运行）

## 主要模块
- `AppDelegate`: 应用入口，创建菜单栏项、全局快捷键与截屏流程
- `OverlayWindowController`: 每块屏幕一个透明覆盖窗口
- `SelectionView`: 处理鼠标拖拽、绘制选区并触发回调
- `HotKeyManager`: 使用 Carbon 注册全局快捷键
- `PinWindowController`: 置顶窗口展示截图与标注
- `PinView`: 渲染图片、箭头和矩形标注

## 关键实现要点
- 使用 `NSScreen.screens` 覆盖多屏
- 将视图坐标转换为屏幕全局坐标
- 对选区做最小尺寸判断，避免空截图

## 运行方式
```bash
cd /Users/yonghu/code/screenshot
swift run ScreenshotApp
```

## 测试
```bash
cd /Users/yonghu/code/screenshot
swift test
```

## 标注操作
- 菜单栏 `Tool: Arrow` / `Tool: Square` 切换工具
- `Undo Annotation` 撤销上一步标注
- `Clear Annotations` 清空标注
- `Copy Annotated Image` 复制带标注的图片到剪贴板

或用 Xcode 打开 `Package.swift`，点击 Run。
