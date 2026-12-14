# 2.0.0-rc.5

- 修复悬浮列表筛选后的自动滚动，区分暂无数据和没有匹配结果。
- 统一搜索框交互，增加清空搜索和重置筛选操作。
- 增加复制成功反馈，优化许可证、内存和组件检查页面的空状态。
- 偏好设置删除和清空操作增加明确确认流程。
- 将 flutter_mana 依赖约束同步升级至 ^2.0.0-rc.5。

# 2.0.0-rc.4

- 隔离各工具顶部、内容、底部与宿主页面的主滚动控制器；内存工具搜索、筛选和排序不再随类列表滚动，日志和请求采集不再打断进行中的手动滚动。
- 修复打开设置或隐藏页面后复制菜单、选项菜单仍可能残留的问题，并保留原页面查询、选择及滚动状态。
- 提高组件检查面板初始高度，将顶部操作、父级路径与下方详情拆为独立滚动区域，避免滚动详情时带动顶部；小屏和大字体下仍保持滚动隔离。
- 重构组件检查面板：支持点选 / 操作模式、命中候选与父级导航、布局 / 属性 / 原始诊断、摘要复制、手机底部收起与桌面拖动，并补充显示设置和选中组件生命周期处理。
- 在 Dio 网络检查器、日志查看器和偏好设置的面板设置中新增数据统计，展示当前保留数量，并为网络和日志展示采集数据估算大小及容量上限。
- 同步升级至第四个候选版本，与核心包和示例应用保持版本一致。
- 将 flutter_mana 依赖约束同步升级至 ^2.0.0-rc.4。

# 2.0.0-rc.3

- 优化网络请求详情标题栏，将复制操作收纳至三点菜单。
- 将搜索标签移入输入框，移除偏好列表顶部留白。
- 修复文本选择手柄的尺寸和拖动命中区域。
- 颜色吸管不再显示或复制 RGBA 值。
- 将 flutter_mana 依赖约束同步升级至 ^2.0.0-rc.3。

# 2.0.0-rc.2

- 修正公共刷新图标，统一圆弧与顺时针箭头的连接和方向。
- 源代码浏览改为自动定位当前可见页面，直接展示页面组件定义文件的高亮源码，保留复制功能并移除搜索框和脚本列表。
- 页面源码定位跳过后台路由与隐藏页面，优先识别嵌套路由中的内层页面，定位失败时显示明确提示。
- 将 flutter_mana 依赖约束同步升级至 ^2.0.0-rc.2。

# 2.0.0-rc.1

- 改用彩色 SVG 图标，移除 PNG base64；面板与悬浮入口使用矢量 Widget，保留按尺寸和像素比生成图像的兼容接口。
- 基于 Flutter 3.50.0 / Dart 3.14.0，将全部插件迁移至 Widgets，移除 Material / Cupertino 导入，不新增 UI 依赖。
- 统一窗口、输入、选择菜单、工具栏、筛选、详情和异步失败／重试布局，支持键盘避让、小屏、大字体与 RTL。
- 将网络与日志采集改为可注入的有界实例；支持独立运行时和可释放的 debugPrint 捕获。
- 记录无响应的网络失败，修正原始请求体、表单、cURL 转义与不可还原上传的处理。
- 偏好编辑改用明确类型与校验；成功保存后再移除旧键，重名保护，清空前确认。
- 修正嵌入坐标、截图释放、触点事件透传、非法网格间距与全局调试开关的恢复。
- 内存诊断显示当前存活大小且不重置 VM 分配统计，移除回调套 Future 和逐函数 RPC；源码改为按脚本浏览。
- 删除旧高亮器、无用页面辅助器及 string_scanner 直接依赖，收敛元数据和本地化逻辑。
- 破坏性变更：采集器不再是单例；业务和插件需显式共享实例，debugPrint 捕获默认关闭。

# 1.4.0

- style: dart format
- chore: update dependencies

# 1.3.1

- feat: add loadAllPlugins function and update version

# 1.3.0

- feat: implement custom syntax highlighting and refactor the code to display components
- chore: update dependencies

# 1.2.0

- feat: add mana_screen_info plugin and documentation
- chore: restrict the development environment

# 1.1.1

- fix: remove activeThumbColor property from Switch

# 1.1.0

- refactor: migrate legacy Flutter project to Dart workspace and streamline codebase
- refactor: improve plugin UI consistency and text selection
- feat: add platform support checks to plugins
- feat: add touch indicator plugin and update UI layouts
- chore: adjust UI layout and dimensions for color sucker and align ruler
- style: reduce icon size

# 1.0.4

- feat: add mana_visual_helper plugin and documentation
- style: dart format

# 1.0.3

- fix: mana_grid bug

# 1.0.2

- feat: add mana_grid plugin and documentation

# 1.0.1

- refactor(ui): preserve state when switching panels
- feat: add mana_license plugin and documentation
- chore: update dependencies and adjust ui
- style: dart format

# 1.0.0

## 首个正式版本发布！

### 插件

- **ManaPackageInfo**：显示应用包信息（版本号、构建号等）。
- **ManaMemoryInfo**：查看内存信息。
- **ManaShowCode**：展示当前页面源码，仅在 Debug 模式生效。
- **ManaLogViewer**：实时日志查看器，支持分类筛选。
- **ManaDeviceInfo**：展示设备硬件、系统信息。
- **ManaColorSucker**：屏幕吸色器，调试颜色取样。
- **ManaDioInspector**：支持 Dio 拦截与请求详情查看。
- **ManaWidgetInfoInspector**：快速查看 Widget 树信息、布局详情。
- **ManaFpsMonitor**：帧率实时监控，辅助性能优化。
- **ManaSharedPreferencesViewer**：以 key-value 方式查看本地缓存。
- **ManaAlignRuler**：标尺工具，辅助对齐与布局调试。