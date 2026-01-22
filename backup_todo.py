#!/usr/bin/env python3
"""
ToDo 应用自动备份脚本
从浏览器 LocalStorage 读取数据并备份到指定目录
"""

import json
import os
import sqlite3
from datetime import datetime
from pathlib import Path

# 配置
BACKUP_DIR = "/Users/pantasia/Documents/AI/ToDo_vibe/task_bk"
STORAGE_KEY = "todo_app_data"

# Chrome/Edge LocalStorage 路径
# macOS 路径示例
CHROME_PROFILE_PATH = os.path.expanduser(
    "~/Library/Application Support/Google/Chrome/Default/Local Storage/leveldb"
)

def ensure_backup_dir():
    """确保备份目录存在"""
    Path(BACKUP_DIR).mkdir(parents=True, exist_ok=True)

def get_chrome_localstorage_path():
    """获取 Chrome LocalStorage 路径"""
    # Chrome 使用 LevelDB 存储 LocalStorage
    # 需要使用特定的方法读取
    possible_paths = [
        os.path.expanduser("~/Library/Application Support/Google/Chrome/Default/Local Storage/leveldb"),
        os.path.expanduser("~/Library/Application Support/Microsoft Edge/Default/Local Storage/leveldb"),
    ]
    
    for path in possible_paths:
        if os.path.exists(path):
            return path
    
    return None

def read_localstorage_simple():
    """
    简化版本：从当前运行的应用中导出数据
    需要用户先手动导出一次，然后脚本可以基于最新的导出文件做增量备份
    """
    print("⚠️  注意：由于浏览器安全限制，无法直接读取 LocalStorage")
    print("📝 请按以下步骤操作：")
    print("1. 在浏览器中点击「导出数据」")
    print("2. 将下载的文件移动到当前目录")
    print("3. 重新运行此脚本进行备份")
    return None

def backup_from_exported_file(source_file):
    """从已导出的文件创建备份"""
    if not os.path.exists(source_file):
        print(f"❌ 源文件不存在: {source_file}")
        return False
    
    ensure_backup_dir()
    
    # 读取源文件
    with open(source_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    # 生成备份文件名
    now = datetime.now()
    timestamp = now.strftime("%Y-%m-%d_%H-%M-%S")
    backup_filename = f"todo-backup-{timestamp}.json"
    backup_path = os.path.join(BACKUP_DIR, backup_filename)
    
    # 保存备份
    with open(backup_path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    
    print(f"✅ 备份成功: {backup_path}")
    print(f"📊 任务数量: {len(data.get('tasks', []))}")
    print(f"📋 清单数量: {len(data.get('lists', []))}")
    print(f"🏷️  标签数量: {len(data.get('tags', []))}")
    
    return True

def auto_backup():
    """主备份函数"""
    print("🔄 开始自动备份...")
    
    # 查找最近下载的导出文件
    download_dir = os.path.expanduser("~/Downloads")
    backup_files = []
    
    for f in os.listdir(download_dir):
        if f.startswith("todo-backup-") and f.endswith(".json"):
            filepath = os.path.join(download_dir, f)
            backup_files.append((filepath, os.path.getmtime(filepath)))
    
    if not backup_files:
        print("⚠️  在下载目录中未找到导出的备份文件")
        read_localstorage_simple()
        return
    
    # 使用最新的文件
    latest_file = max(backup_files, key=lambda x: x[1])[0]
    print(f"📂 找到最新导出文件: {os.path.basename(latest_file)}")
    
    # 创建备份
    backup_from_exported_file(latest_file)

if __name__ == "__main__":
    print("=" * 60)
    print("📦 ToDo 应用自动备份工具 V1.0")
    print("=" * 60)
    auto_backup()
    print("\n💡 提示：可以将此脚本添加到 crontab 定时运行")
    print("   例如：每天凌晨 2 点自动备份")
    print("   crontab 命令：0 2 * * * python3 /path/to/backup_todo.py")
