# 盖世游戏存档自动同步

启动游戏时自动同步一次，之后每隔 5 分钟自动同步存档。

---

## 使用方法

### 1. 重命名启动文件

将以下文件改成对应游戏名称（以《闪之轨迹3》为例）：

- `run.exe` → `ToCS3.exe`
- `run.bat` → `ToCS3.bat`
- `run.conf` → `ToCS3.conf`

---

### 2. 在盖世游戏中配置启动项

在盖世游戏中：

- 选择 `ToCS3.exe` 作为游戏启动程序
- 启动参数填写：

```bat
ToCS3.bat
```

---

### 3. 修改配置文件

编辑 `ToCS3.conf`：

```bat
set BIN=C:\ToCS3\bin\x64\ed8_3_PC_JP.exe
```

实际游戏 EXE 路径。

```bat
set LOCAL=C:\users\steamuser\Saved Games\Falcom\ed8_psv3
```

盖世游戏容器中的本地存档目录。

```bat
set REMOTE=dav:SandboxGame/drive/D/Users/moon/Saved Games/Falcom/ed8_psv3
```

远程 WebDAV 存档目录。  
其中 `dav` 为 rclone 配置中的 WebDAV 节点名称。

---

## 文件放置位置

将以下文件全部放到 Android 的“下载目录”中：

也就是盖世游戏容器里的：

```text
D:\
```

需要放入的文件：

- `ToCS3.exe`
- `ToCS3.bat`
- `ToCS3.conf`
- `rclone.exe`
- `rclone.conf`

---

# WebDAV 服务端搭建

推荐使用：

- OpenList  
  https://openlist.team/

---

## 配置 rclone

下载 rclone：

https://rclone.org/downloads/

注意：

> 请务必下载 32 位版本。  
> 64 位版本在盖世游戏环境中可能无法正常运行。

---

### 配置 WebDAV 节点

在 Windows CMD 中执行：

```bat
rclone config
```

按照提示配置 WebDAV 节点。

配置完成后会生成：

```text
rclone.conf
```

最后将：

- `rclone.exe`
- `rclone.conf`

一起复制到 Android 下载目录（D 盘根目录）。

---

# 测试同步

进入盖世游戏后联网启动游戏：

- 启动时会自动同步一次存档
- 之后每隔 5 分钟自动同步
- 可以观察日志确认是否同步成功

如果同步正常，就说明配置完成。