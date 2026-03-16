# 托盘图标说明

此目录应包含以下图标文件：

## Windows 托盘图标
- `tray_icon.ico` - Windows 系统托盘图标
  - 推荐尺寸：16x16, 32x32, 64x64 像素（多尺寸 ICO）
  - 格式：ICO (Windows 图标格式)
  - 颜色：霓虹青色 (#00FFFF) 圆形时钟图标

## 创建方法

### 方法1: 使用在线工具
1. 访问 https://icoconvert.com/
2. 上传一个 PNG 图片
3. 选择 16x16, 32x32, 64x64 尺寸
4. 下载生成的 ICO 文件

### 方法2: 使用 ImageMagick
```bash
# 从 PNG 创建多尺寸 ICO
convert clock_icon.png -define icon:auto-resize=16,32,64 tray_icon.ico
```

### 方法3: 使用 Figma/Photoshop
1. 创建 64x64 的圆形图标
2. 使用霓虹青色 (#00FFFF) 作为主色
3. 导出为 PNG，然后转换为 ICO

## 临时替代方案

如果没有图标文件，可以暂时注释掉 `tray_service.dart` 中的 `setIcon` 调用：

```dart
// await trayManager.setIcon('assets/icons/tray_icon.ico');
```