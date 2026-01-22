/**
 * Todo 应用 - 核心逻辑 V1.2
 * 功能：任务增删改查、清单管理、标签管理、视图优化、软删除
 */

// ========== 存储键名 ==========
const STORAGE_KEY = 'todo_app_data';

// ========== 应用状态 ==========
let state = {
    tasks: [],
    lists: [
        { id: 'default', name: '默认清单', color: '#6366F1', order: 0 }
    ],
    tags: [],
    currentView: 'today',
    selectedTaskId: null,
    editingListId: null,  // 正在编辑的清单 ID
    editingTagId: null,   // 正在编辑的标签 ID
    contextMenuTarget: null // 右键菜单目标
};

// ========== 工具函数 ==========

function generateId() {
    return Date.now().toString(36) + Math.random().toString(36).substr(2);
}

function getTodayString() {
    return new Date().toISOString().split('T')[0];
}

function getDaysDiff(dateStr) {
    if (!dateStr) return Infinity;
    const today = new Date(getTodayString());
    const target = new Date(dateStr);
    const diffTime = target.getTime() - today.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
}

function formatDueDate(dateStr) {
    if (!dateStr) return { text: '', className: '' };

    const diff = getDaysDiff(dateStr);

    if (diff < 0) {
        return { text: `已过期 ${Math.abs(diff)} 天`, className: 'overdue' };
    } else if (diff === 0) {
        return { text: '今天', className: 'today' };
    } else if (diff === 1) {
        return { text: '明天', className: '' };
    } else if (diff <= 7) {
        const days = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
        const date = new Date(dateStr);
        return { text: days[date.getDay()], className: '' };
    } else {
        const date = new Date(dateStr);
        return { text: `${date.getMonth() + 1}月${date.getDate()}日`, className: '' };
    }
}

function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// ========== 数据持久化 ==========

function saveData() {
    const data = {
        tasks: state.tasks,
        lists: state.lists,
        tags: state.tags
    };
    localStorage.setItem(STORAGE_KEY, JSON.stringify(data));
}

function loadData() {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (saved) {
        try {
            const data = JSON.parse(saved);
            state.tasks = data.tasks || [];
            state.lists = data.lists || state.lists;
            state.tags = data.tags || [];
        } catch (e) {
            console.error('数据加载失败:', e);
        }
    }
}

// ========== 数据备份功能 V1.3 ==========

/**
 * 导出数据到指定目录（使用 File System Access API）
 */
async function exportData() {
    const data = {
        version: '1.3',
        exportDate: new Date().toISOString(),
        tasks: state.tasks,
        lists: state.lists,
        tags: state.tags
    };

    const jsonStr = JSON.stringify(data, null, 2);

    const now = new Date();
    const dateStr = now.toISOString().split('T')[0];
    const timeStr = now.toTimeString().slice(0, 5).replace(':', '-');
    const filename = `todo-backup-${dateStr}_${timeStr}.json`;

    // 尝试使用 File System Access API
    if ('showSaveFilePicker' in window) {
        try {
            // 如果有保存的目录句柄，直接使用
            let dirHandle = state.exportDirHandle;

            // 如果没有或已失效，请求新的目录授权
            if (!dirHandle) {
                // 请求选择目录
                dirHandle = await window.showDirectoryPicker({
                    mode: 'readwrite',
                    startIn: 'documents'
                });

                // 保存目录句柄供下次使用
                state.exportDirHandle = dirHandle;

                showToast('已授权保存目录，后续将自动保存到该位置');
            }

            // 在选定目录中创建文件
            const fileHandle = await dirHandle.getFileHandle(filename, { create: true });
            const writable = await fileHandle.createWritable();
            await writable.write(jsonStr);
            await writable.close();

            showToast(`数据已导出到: ${dirHandle.name}/${filename}`);

        } catch (err) {
            if (err.name === 'AbortError') {
                showToast('已取消导出操作');
                return;
            }

            console.error('File System Access API 导出失败:', err);
            // 降级到传统下载方式
            exportDataFallback(jsonStr, filename);
        }
    } else {
        // 浏览器不支持，使用传统下载
        exportDataFallback(jsonStr, filename);
        showToast('⚠️ 浏览器不支持指定目录保存，已下载到默认位置');
    }
}

/**
 * 降级方案：传统文件下载
 */
function exportDataFallback(jsonStr, filename) {
    const blob = new Blob([jsonStr], { type: 'application/json' });
    const url = URL.createObjectURL(blob);

    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    a.click();

    URL.revokeObjectURL(url);
    showToast(`数据已导出: ${filename}`);

}

/**
 * 从 JSON 文件导入数据
 */
function importData(file) {
    if (!file) return;

    const reader = new FileReader();
    reader.onload = (e) => {
        try {
            const data = JSON.parse(e.target.result);

            // 数据验证
            if (!data.tasks || !Array.isArray(data.tasks)) {
                throw new Error('无效的备份文件：缺少任务数据');
            }

            // 确认导入
            if (!confirm(`确认导入备份数据？\n\n导出时间: ${data.exportDate || '未知'}\n任务数量: ${data.tasks.length}\n清单数量: ${data.lists?.length || 0}\n标签数量: ${data.tags?.length || 0}\n\n⚠️ 当前数据将被覆盖！`)) {
                return;
            }

            // 导入数据
            state.tasks = data.tasks || [];
            state.lists = data.lists || [{ id: 'default', name: '默认清单', color: '#6366F1', order: 0 }];
            state.tags = data.tags || [];

            // 保存到 LocalStorage
            saveData();

            // 重新渲染界面
            renderSidebar();
            switchView(state.currentView);

            showToast('数据导入成功！');
        } catch (e) {
            console.error('数据导入失败:', e);
            alert(`导入失败: ${e.message}`);
        }
    };

    reader.readAsText(file);
}


// ========== 清单操作 ==========

function addList(name, color) {
    const list = {
        id: generateId(),
        name: name.trim(),
        color: color,
        order: state.lists.length
    };
    state.lists.push(list);
    saveData();
    return list;
}

function updateList(listId, updates) {
    const list = state.lists.find(l => l.id === listId);
    if (!list) return null;
    Object.assign(list, updates);
    saveData();
    return list;
}

function deleteList(listId) {
    if (listId === 'default') {
        showToast('默认清单不能删除', 'error');
        return false;
    }

    const index = state.lists.findIndex(l => l.id === listId);
    if (index === -1) return false;

    // 将该清单下的任务移到默认清单
    state.tasks.forEach(task => {
        if (task.listId === listId) {
            task.listId = 'default';
        }
    });

    state.lists.splice(index, 1);
    saveData();
    return true;
}

function getListById(listId) {
    return state.lists.find(l => l.id === listId) || state.lists[0];
}

// ========== 标签操作 ==========

function addTag(name, color) {
    const tag = {
        id: generateId(),
        name: name.trim(),
        color: color
    };
    state.tags.push(tag);
    saveData();
    renderSidebar();
    renderTaskList();
    return tag;
}

function updateTag(tagId, updates) {
    const tag = state.tags.find(t => t.id === tagId);
    if (!tag) return null;
    Object.assign(tag, updates);
    saveData();
    renderSidebar();
    renderTaskList();
    return tag;
}

function deleteTag(tagId) {
    const index = state.tags.findIndex(t => t.id === tagId);
    if (index === -1) return false;

    // 从所有任务中移除该标签
    state.tasks.forEach(task => {
        const tagIndex = task.tagIds.indexOf(tagId);
        if (tagIndex !== -1) {
            task.tagIds.splice(tagIndex, 1);
        }
    });

    state.tags.splice(index, 1);
    saveData();
    renderSidebar();
    renderTaskList();
    return true;
}

function getTagById(tagId) {
    return state.tags.find(t => t.id === tagId);
}

// ========== 任务操作 ==========

function addTask(title) {
    const now = Date.now();

    // 根据当前视图决定任务属性
    let listId = 'default';
    let dueDate = null;

    if (state.currentView === 'today') {
        dueDate = getTodayString();
    } else if (state.currentView.startsWith('list:')) {
        listId = state.currentView.replace('list:', '');
    }

    const task = {
        id: generateId(),
        title: title.trim(),
        completed: false,
        deleted: false,  // V1.2: 软删除标记
        priority: 'none',
        dueDate: dueDate,
        listId: listId,
        tagIds: [],
        notes: '',
        createdAt: now,
        updatedAt: now
    };

    state.tasks.unshift(task);
    saveData();
    return task;
}

function updateTask(taskId, updates) {
    const task = state.tasks.find(t => t.id === taskId);
    if (!task) return null;

    Object.assign(task, updates, { updatedAt: Date.now() });
    saveData();
    return task;
}

// 软删除任务（移入回收站）
function deleteTask(taskId) {
    const task = state.tasks.find(t => t.id === taskId);
    if (!task) return false;

    task.deleted = true;
    task.deletedAt = Date.now();
    task.updatedAt = Date.now();
    saveData();

    if (state.selectedTaskId === taskId) {
        state.selectedTaskId = null;
        hideDetailPanel();
    }

    return true;
}

// 永久删除任务
function permanentDeleteTask(taskId) {
    const index = state.tasks.findIndex(t => t.id === taskId);
    if (index === -1) return false;

    state.tasks.splice(index, 1);
    saveData();

    if (state.selectedTaskId === taskId) {
        state.selectedTaskId = null;
        hideDetailPanel();
    }

    return true;
}

// 恢复已删除的任务
function restoreTask(taskId) {
    const task = state.tasks.find(t => t.id === taskId);
    if (!task) return false;

    task.deleted = false;
    delete task.deletedAt;
    task.updatedAt = Date.now();
    saveData();
    return true;
}

function toggleTaskComplete(taskId) {
    const task = state.tasks.find(t => t.id === taskId);
    if (!task) return null;

    task.completed = !task.completed;
    task.updatedAt = Date.now();
    saveData();
    return task;
}

function toggleTaskTag(taskId, tagId) {
    const task = state.tasks.find(t => t.id === taskId);
    if (!task) return null;

    const index = task.tagIds.indexOf(tagId);
    if (index === -1) {
        task.tagIds.push(tagId);
    } else {
        task.tagIds.splice(index, 1);
    }

    task.updatedAt = Date.now();
    saveData();
    return task;
}

function getFilteredTasks() {
    let filtered = [...state.tasks];

    // V1.2: 根据视图筛选
    switch (state.currentView) {
        case 'today':
            // 今天：截止日期是今天或已过期，未删除，未完成
            filtered = filtered.filter(t => {
                if (t.deleted || t.completed) return false;
                if (!t.dueDate) return false;
                return getDaysDiff(t.dueDate) <= 0;
            });
            break;
        case 'week':
            // 最近7天：截止日期在未来7天内，未删除，未完成
            filtered = filtered.filter(t => {
                if (t.deleted || t.completed) return false;
                if (!t.dueDate) return false;
                const diff = getDaysDiff(t.dueDate);
                return diff > 0 && diff <= 7;
            });
            break;
        case 'later':
            // 更远：截止日期超过7天，未删除，未完成
            filtered = filtered.filter(t => {
                if (t.deleted || t.completed) return false;
                if (!t.dueDate) return false;
                return getDaysDiff(t.dueDate) > 7;
            });
            break;
        case 'inbox':
            // 收集箱：无截止日期，未删除，未完成
            filtered = filtered.filter(t => !t.deleted && !t.completed && !t.dueDate);
            break;
        case 'completed':
            // 已完成：所有已完成任务，未删除
            filtered = filtered.filter(t => !t.deleted && t.completed);
            break;
        case 'trash':
            // 已删除：所有软删除的任务
            filtered = filtered.filter(t => t.deleted);
            break;
        default:
            // 清单视图：排除已删除
            if (state.currentView.startsWith('list:')) {
                const listId = state.currentView.replace('list:', '');
                filtered = filtered.filter(t => !t.deleted && t.listId === listId);
            }
            // 标签视图：排除已删除
            if (state.currentView.startsWith('tag:')) {
                const tagId = state.currentView.replace('tag:', '');
                filtered = filtered.filter(t => !t.deleted && t.tagIds.includes(tagId));
            }
    }

    const pending = filtered
        .filter(t => !t.completed)
        .sort((a, b) => {
            const priorityOrder = { high: 0, medium: 1, low: 2, none: 3 };
            const pDiff = priorityOrder[a.priority] - priorityOrder[b.priority];
            if (pDiff !== 0) return pDiff;
            return b.createdAt - a.createdAt;
        });

    const completed = filtered
        .filter(t => t.completed)
        .sort((a, b) => b.updatedAt - a.updatedAt);

    return { pending, completed };
}

// ========== UI 渲染 ==========

function renderSidebar() {
    renderListsSidebar();
    renderTagsSidebar();
    updateViewCounts();
}

function renderListsSidebar() {
    const container = document.getElementById('list-container');

    const html = state.lists.map(list => {
        const taskCount = state.tasks.filter(t => !t.deleted && !t.completed && t.listId === list.id).length;
        const isActive = state.currentView === `list:${list.id}`;

        return `
            <li class="nav-item ${isActive ? 'active' : ''}" 
                data-list="${list.id}"
                data-context-type="list">
                <span class="color-dot" style="background-color: ${list.color}"></span>
                <span class="nav-label">${escapeHtml(list.name)}</span>
                <span class="nav-count">${taskCount}</span>
            </li>
        `;
    }).join('');

    container.innerHTML = html;

    // 绑定点击事件
    container.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', () => {
            switchView(`list:${item.dataset.list}`);
        });

        // 右键菜单
        item.addEventListener('contextmenu', (e) => {
            e.preventDefault();
            showContextMenu(e.clientX, e.clientY, 'list', item.dataset.list);
        });
    });
}

function renderTagsSidebar() {
    const container = document.getElementById('tag-container');

    if (state.tags.length === 0) {
        container.innerHTML = '<li class="empty-tags-hint">暂无标签，点击 + 创建</li>';
        return;
    }

    const html = state.tags.map(tag => {
        const taskCount = state.tasks.filter(t => !t.deleted && !t.completed && t.tagIds.includes(tag.id)).length;
        const isActive = state.currentView === `tag:${tag.id}`;

        return `
            <li class="nav-item ${isActive ? 'active' : ''}" 
                data-tag="${tag.id}"
                data-context-type="tag">
                <span class="color-dot" style="background-color: ${tag.color}"></span>
                <span class="nav-label">${escapeHtml(tag.name)}</span>
                <span class="nav-count">${taskCount}</span>
            </li>
        `;
    }).join('');

    container.innerHTML = html;

    // 绑定点击事件
    container.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', () => {
            switchView(`tag:${item.dataset.tag}`);
        });

        // 右键菜单
        item.addEventListener('contextmenu', (e) => {
            e.preventDefault();
            showContextMenu(e.clientX, e.clientY, 'tag', item.dataset.tag);
        });
    });
}

function renderTaskList() {
    // 收集箱视图和已完成视图：采用分组显示
    if (state.currentView === 'inbox') {
        renderInboxGroupedView();
        return;
    }

    if (state.currentView === 'completed') {
        renderCompletedGroupedView();
        return;
    }

    const { pending, completed } = getFilteredTasks();

    const pendingContainer = document.getElementById('pending-tasks');
    if (pending.length === 0 && completed.length === 0) {
        pendingContainer.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">✨</div>
                <div class="empty-state-title">暂无待办任务</div>
                <div class="empty-state-desc">在上方输入框添加新任务</div>
            </div>
        `;
    } else if (pending.length === 0) {
        pendingContainer.innerHTML = '';
    } else {
        pendingContainer.innerHTML = pending.map(task => createTaskCard(task)).join('');
    }

    const completedContainer = document.getElementById('completed-tasks');
    completedContainer.innerHTML = completed.map(task => createTaskCard(task)).join('');

    document.getElementById('completed-count').textContent = completed.length;

    updateViewCounts();
    bindTaskCardEvents();
}

/**
 * 收集箱分组视图渲染
 * 汇总所有任务，按分组标题（今天/更远/无日期/已完成）分类展示
 */
function renderInboxGroupedView() {
    // 获取所有未删除的任务
    const allTasks = state.tasks.filter(t => !t.deleted);

    // 按分组分类
    const groups = {
        today: [],    // 今天（含过期）
        week: [],     // 最近7天
        later: [],    // 更远
        noDate: [],   // 无日期
        completed: [] // 已完成
    };

    allTasks.forEach(task => {
        if (task.completed) {
            groups.completed.push(task);
        } else if (!task.dueDate) {
            groups.noDate.push(task);
        } else {
            const diff = getDaysDiff(task.dueDate);
            if (diff <= 0) {
                groups.today.push(task);
            } else if (diff <= 7) {
                groups.week.push(task);
            } else {
                groups.later.push(task);
            }
        }
    });

    // 对每个分组内的任务排序
    const sortPending = (a, b) => {
        const priorityOrder = { high: 0, medium: 1, low: 2, none: 3 };
        const pDiff = priorityOrder[a.priority] - priorityOrder[b.priority];
        if (pDiff !== 0) return pDiff;
        return b.createdAt - a.createdAt;
    };

    groups.today.sort(sortPending);
    groups.week.sort(sortPending);
    groups.later.sort(sortPending);
    groups.noDate.sort(sortPending);
    groups.completed.sort((a, b) => b.updatedAt - a.updatedAt);

    // 渲染分组视图
    const pendingContainer = document.getElementById('pending-tasks');
    const completedContainer = document.getElementById('completed-tasks');

    let html = '';

    // 今天分组
    if (groups.today.length > 0) {
        html += createGroupSection('today', '📅 今天', groups.today);
    }

    // 最近7天分组
    if (groups.week.length > 0) {
        html += createGroupSection('week', '📆 最近 7 天', groups.week);
    }

    // 更远分组
    if (groups.later.length > 0) {
        html += createGroupSection('later', '🗓️ 更远', groups.later);
    }

    // 无日期分组
    if (groups.noDate.length > 0) {
        html += createGroupSection('noDate', '📥 无日期', groups.noDate);
    }

    // 如果所有分组都为空
    if (html === '') {
        html = `
            <div class="empty-state">
                <div class="empty-state-icon">📥</div>
                <div class="empty-state-title">收集箱为空</div>
                <div class="empty-state-desc">添加任务开始计划你的工作</div>
            </div>
        `;
    }

    pendingContainer.innerHTML = html;

    // 已完成分组（显示在底部折叠区域）
    completedContainer.innerHTML = groups.completed.map(task => createTaskCard(task)).join('');
    document.getElementById('completed-count').textContent = groups.completed.length;

    updateViewCounts();
    bindTaskCardEvents();
    bindGroupToggleEvents();
}

/**
 * 创建分组区块 HTML
 */
function createGroupSection(groupId, title, tasks) {
    const isCollapsed = state.collapsedGroups && state.collapsedGroups[groupId];

    return `
        <div class="task-group" data-group="${groupId}">
            <div class="task-group-header ${isCollapsed ? 'collapsed' : ''}">
                <span class="group-toggle-icon">${isCollapsed ? '▶' : '▼'}</span>
                <span class="group-title">${title}</span>
                <span class="group-count">${tasks.length}</span>
            </div>
            <ul class="task-group-list ${isCollapsed ? 'collapsed' : ''}">
                ${tasks.map(task => createTaskCard(task)).join('')}
            </ul>
        </div>
    `;
}

/**
 * 绑定分组折叠事件
 */
function bindGroupToggleEvents() {
    // 初始化折叠状态存储
    if (!state.collapsedGroups) {
        state.collapsedGroups = {};
    }

    document.querySelectorAll('.task-group-header').forEach(header => {
        header.addEventListener('click', () => {
            const group = header.closest('.task-group');
            const groupId = group.dataset.group;
            const list = group.querySelector('.task-group-list');
            const icon = header.querySelector('.group-toggle-icon');

            // 切换折叠状态
            const isCollapsed = header.classList.toggle('collapsed');
            list.classList.toggle('collapsed', isCollapsed);
            icon.textContent = isCollapsed ? '▶' : '▼';

            // 保存折叠状态
            state.collapsedGroups[groupId] = isCollapsed;
        });
    });
}

/**
 * 已完成视图分组渲染
 * 按照与收集箱相同的方式分组展示已完成任务
 */
function renderCompletedGroupedView() {
    // 获取所有已完成且未删除的任务
    const completedTasks = state.tasks.filter(t => !t.deleted && t.completed);

    // 按分组分类
    const groups = {
        today: [],    // 今天
        week: [],     // 最近7天
        later: [],    // 更远
        noDate: []    // 无日期
    };

    completedTasks.forEach(task => {
        if (!task.dueDate) {
            groups.noDate.push(task);
        } else {
            const diff = getDaysDiff(task.dueDate);
            if (diff <= 0) {
                groups.today.push(task);
            } else if (diff <= 7) {
                groups.week.push(task);
            } else {
                groups.later.push(task);
            }
        }
    });

    // 对每个分组内的任务按完成时间排序
    const sortByCompleted = (a, b) => b.updatedAt - a.updatedAt;

    groups.today.sort(sortByCompleted);
    groups.week.sort(sortByCompleted);
    groups.later.sort(sortByCompleted);
    groups.noDate.sort(sortByCompleted);

    // 渲染分组视图
    const pendingContainer = document.getElementById('pending-tasks');
    const completedContainer = document.getElementById('completed-tasks');

    let html = '';

    // 今天分组
    if (groups.today.length > 0) {
        html += createGroupSection('completed-today', '📅 今天', groups.today);
    }

    // 最近7天分组
    if (groups.week.length > 0) {
        html += createGroupSection('completed-week', '📆 最近 7 天', groups.week);
    }

    // 更远分组
    if (groups.later.length > 0) {
        html += createGroupSection('completed-later', '🗓️ 更远', groups.later);
    }

    // 无日期分组
    if (groups.noDate.length > 0) {
        html += createGroupSection('completed-noDate', '📥 无日期', groups.noDate);
    }

    // 如果没有已完成任务
    if (html === '') {
        html = `
            <div class="empty-state">
                <div class="empty-state-icon">✅</div>
                <div class="empty-state-title">暂无已完成任务</div>
                <div class="empty-state-desc">完成任务后会在这里显示</div>
            </div>
        `;
    }

    pendingContainer.innerHTML = html;
    completedContainer.innerHTML = '';
    document.getElementById('completed-count').textContent = 0;

    updateViewCounts();
    bindTaskCardEvents();
    bindGroupToggleEvents();
}


function createTaskCard(task) {
    const dueInfo = formatDueDate(task.dueDate);
    const isActive = state.selectedTaskId === task.id;

    const tagsHtml = task.tagIds.map(tagId => {
        const tag = getTagById(tagId);
        return tag ? `<span class="task-tag" style="background-color: ${tag.color}">${escapeHtml(tag.name)}</span>` : '';
    }).join('');

    return `
        <li class="task-card ${task.completed ? 'completed' : ''} ${isActive ? 'active' : ''}" 
            data-task-id="${task.id}">
            ${task.priority !== 'none' ? `<div class="priority-indicator ${task.priority}"></div>` : ''}
            <label class="task-checkbox">
                <input type="checkbox" ${task.completed ? 'checked' : ''} data-action="toggle">
                <span class="checkmark"></span>
            </label>
            <div class="task-content">
                <div class="task-title">${escapeHtml(task.title)}</div>
                <div class="task-meta">
                    ${dueInfo.text ? `<span class="task-due ${dueInfo.className}">📅 ${dueInfo.text}</span>` : ''}
                    <div class="task-tags">${tagsHtml}</div>
                </div>
            </div>
        </li>
    `;
}

function updateViewCounts() {
    // 今天（包含过期）
    const todayCount = state.tasks.filter(t => {
        if (t.deleted || t.completed || !t.dueDate) return false;
        return getDaysDiff(t.dueDate) <= 0;
    }).length;
    document.getElementById('count-today').textContent = todayCount;

    // 最近7天（不含今天）
    const weekCount = state.tasks.filter(t => {
        if (t.deleted || t.completed || !t.dueDate) return false;
        const diff = getDaysDiff(t.dueDate);
        return diff > 0 && diff <= 7;
    }).length;
    document.getElementById('count-week').textContent = weekCount;

    // 更远（超过7天）
    const laterCount = state.tasks.filter(t => {
        if (t.deleted || t.completed || !t.dueDate) return false;
        return getDaysDiff(t.dueDate) > 7;
    }).length;
    document.getElementById('count-later').textContent = laterCount;

    // 收集箱（无日期）
    const inboxCount = state.tasks.filter(t => !t.deleted && !t.completed && !t.dueDate).length;
    document.getElementById('count-inbox').textContent = inboxCount;

    // 已完成
    const completedCount = state.tasks.filter(t => !t.deleted && t.completed).length;
    document.getElementById('count-completed').textContent = completedCount;

    // 已删除
    const trashCount = state.tasks.filter(t => t.deleted).length;
    document.getElementById('count-trash').textContent = trashCount;
}

// ========== 详情面板 ==========

function showDetailPanel(task) {
    state.selectedTaskId = task.id;

    const panel = document.getElementById('detail-panel');
    panel.classList.remove('hidden');

    document.getElementById('detail-title').value = task.title;
    document.getElementById('detail-due-date').value = task.dueDate || '';
    document.getElementById('detail-notes').value = task.notes || '';

    updateDueStatus(task.dueDate);

    // 优先级
    document.querySelectorAll('.priority-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.priority === task.priority);
    });

    // 标签
    renderDetailTags(task);

    // 清单
    const list = getListById(task.listId);
    document.getElementById('detail-list-color').style.backgroundColor = list.color;
    document.getElementById('detail-list-name').textContent = list.name;

    renderTaskList();
}

function renderDetailTags(task) {
    const container = document.getElementById('detail-tags');

    const tagsHtml = task.tagIds.map(tagId => {
        const tag = getTagById(tagId);
        return tag ? `
            <span class="detail-tag" style="background-color: ${tag.color}" data-tag-id="${tag.id}">
                ${escapeHtml(tag.name)}
                <span class="remove-tag" data-remove-tag="${tag.id}">×</span>
            </span>
        ` : '';
    }).join('');

    container.innerHTML = tagsHtml + '<button class="btn-add-tag" id="btn-add-task-tag">+ 添加标签</button>';

    // 绑定移除标签事件
    container.querySelectorAll('.remove-tag').forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const tagId = btn.dataset.removeTag;
            toggleTaskTag(state.selectedTaskId, tagId);
            const updatedTask = state.tasks.find(t => t.id === state.selectedTaskId);
            if (updatedTask) {
                renderDetailTags(updatedTask);
                renderTaskList();
                renderSidebar(); // 💡 增加侧边栏刷新，更新标签统计
            }
        });
    });

    // 绑定添加标签按钮
    document.getElementById('btn-add-task-tag').addEventListener('click', (e) => {
        e.stopPropagation();
        showTagPopover(e.target);
    });
}

function hideDetailPanel() {
    state.selectedTaskId = null;
    document.getElementById('detail-panel').classList.add('hidden');
    renderTaskList();
}

function updateDueStatus(dateStr) {
    const statusEl = document.getElementById('due-status');
    if (!dateStr) {
        statusEl.textContent = '';
        statusEl.className = 'due-status';
        return;
    }

    const diff = getDaysDiff(dateStr);
    if (diff < 0) {
        statusEl.textContent = `已过期 ${Math.abs(diff)} 天`;
        statusEl.className = 'due-status overdue';
    } else if (diff === 0) {
        statusEl.textContent = '今天到期';
        statusEl.className = 'due-status';
    } else {
        statusEl.textContent = `剩余 ${diff} 天`;
        statusEl.className = 'due-status';
    }
}

// ========== 弹窗和弹出层 ==========

function showListModal(editId = null) {
    state.editingListId = editId;
    const modal = document.getElementById('list-modal');
    const title = document.getElementById('list-modal-title');
    const nameInput = document.getElementById('list-name-input');
    const colorPicker = document.getElementById('list-color-picker');

    if (editId) {
        const list = getListById(editId);
        title.textContent = '编辑清单';
        nameInput.value = list.name;
        colorPicker.querySelectorAll('.color-option').forEach(btn => {
            btn.classList.toggle('active', btn.dataset.color === list.color);
        });
    } else {
        title.textContent = '新建清单';
        nameInput.value = '';
        colorPicker.querySelectorAll('.color-option').forEach((btn, i) => {
            btn.classList.toggle('active', i === 0);
        });
    }

    modal.classList.remove('hidden');
    nameInput.focus();
}

function hideListModal() {
    document.getElementById('list-modal').classList.add('hidden');
    state.editingListId = null;
}

function showTagModal(editId = null) {
    state.editingTagId = editId;
    const modal = document.getElementById('tag-modal');
    const title = document.getElementById('tag-modal-title');
    const nameInput = document.getElementById('tag-name-input');
    const colorPicker = document.getElementById('tag-color-picker');

    if (editId) {
        const tag = getTagById(editId);
        title.textContent = '编辑标签';
        nameInput.value = tag.name;
        colorPicker.querySelectorAll('.color-option').forEach(btn => {
            btn.classList.toggle('active', btn.dataset.color === tag.color);
        });
    } else {
        title.textContent = '新建标签';
        nameInput.value = '';
        colorPicker.querySelectorAll('.color-option').forEach((btn, i) => {
            btn.classList.toggle('active', i === 0);
        });
    }

    modal.classList.remove('hidden');
    nameInput.focus();
}

function hideTagModal() {
    document.getElementById('tag-modal').classList.add('hidden');
    state.editingTagId = null;
}

function showTagPopover(anchor) {
    const popover = document.getElementById('tag-popover');
    const list = document.getElementById('tag-select-list');

    const task = state.tasks.find(t => t.id === state.selectedTaskId);
    if (!task) return;

    if (state.tags.length === 0) {
        list.innerHTML = '<li class="empty-tags-hint">暂无标签</li>';
    } else {
        list.innerHTML = state.tags.map(tag => {
            const isSelected = task.tagIds.includes(tag.id);
            return `
                <li class="tag-select-item ${isSelected ? 'selected' : ''}" data-tag-id="${tag.id}">
                    <span class="tag-select-checkbox">${isSelected ? '✓' : ''}</span>
                    <span class="tag-color" style="background-color: ${tag.color}"></span>
                    <span>${escapeHtml(tag.name)}</span>
                </li>
            `;
        }).join('');
    }

    // 定位
    const rect = anchor.getBoundingClientRect();
    popover.style.top = `${rect.bottom + 4}px`;
    popover.style.left = `${rect.left}px`;
    popover.classList.remove('hidden');

    // 绑定选择事件
    list.querySelectorAll('.tag-select-item').forEach(item => {
        item.addEventListener('click', () => {
            const tagId = item.dataset.tagId;
            toggleTaskTag(state.selectedTaskId, tagId);

            const updatedTask = state.tasks.find(t => t.id === state.selectedTaskId);
            if (updatedTask) {
                renderDetailTags(updatedTask);
                showTagPopover(anchor); // 刷新弹出层
                renderTaskList();
                renderSidebar(); // 💡 增加侧边栏刷新，更新标签统计
            }
        });
    });
}

function hideTagPopover() {
    document.getElementById('tag-popover').classList.add('hidden');
}

function showListPopover(anchor) {
    const popover = document.getElementById('list-popover');
    const list = document.getElementById('list-select-list');

    const task = state.tasks.find(t => t.id === state.selectedTaskId);
    if (!task) return;

    list.innerHTML = state.lists.map(l => {
        const isSelected = task.listId === l.id;
        return `
            <li class="list-select-item ${isSelected ? 'selected' : ''}" data-list-id="${l.id}">
                <span class="list-color-dot" style="background-color: ${l.color}"></span>
                <span>${escapeHtml(l.name)}</span>
            </li>
        `;
    }).join('');

    const rect = anchor.getBoundingClientRect();
    popover.style.top = `${rect.bottom + 4}px`;
    popover.style.left = `${rect.left}px`;
    popover.classList.remove('hidden');

    list.querySelectorAll('.list-select-item').forEach(item => {
        item.addEventListener('click', () => {
            const listId = item.dataset.listId;
            updateTask(state.selectedTaskId, { listId });

            const selectedList = getListById(listId);
            document.getElementById('detail-list-color').style.backgroundColor = selectedList.color;
            document.getElementById('detail-list-name').textContent = selectedList.name;

            hideListPopover();
            renderTaskList();
            renderSidebar();
        });
    });
}

function hideListPopover() {
    document.getElementById('list-popover').classList.add('hidden');
}

function showContextMenu(x, y, type, id) {
    state.contextMenuTarget = { type, id };

    const menu = document.getElementById('context-menu');
    menu.style.top = `${y}px`;
    menu.style.left = `${x}px`;
    menu.classList.remove('hidden');
}

function hideContextMenu() {
    document.getElementById('context-menu').classList.add('hidden');
    state.contextMenuTarget = null;
}

function showDeleteModal() {
    document.getElementById('delete-modal').classList.remove('hidden');
}

function hideDeleteModal() {
    document.getElementById('delete-modal').classList.add('hidden');
}

function showToast(message, type = 'success') {
    const container = document.getElementById('toast-container');
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.textContent = message;
    container.appendChild(toast);

    setTimeout(() => {
        toast.remove();
    }, 3000);
}

// ========== 视图切换 ==========

function switchView(view) {
    state.currentView = view;
    state.selectedTaskId = null;

    // 更新智能视图激活状态
    document.querySelectorAll('.nav-item[data-view]').forEach(item => {
        item.classList.toggle('active', item.dataset.view === view);
    });

    // 更新清单激活状态
    document.querySelectorAll('#list-container .nav-item').forEach(item => {
        item.classList.toggle('active', `list:${item.dataset.list}` === view);
    });

    // 更新标签激活状态
    document.querySelectorAll('#tag-container .nav-item').forEach(item => {
        item.classList.toggle('active', `tag:${item.dataset.tag}` === view);
    });

    // 更新标题
    let title = view;
    const titles = {
        'today': '今天',
        'week': '最近 7 天',
        'later': '更远',
        'inbox': '收集箱',
        'completed': '已完成',
        'trash': '已删除'
    };

    if (titles[view]) {
        title = titles[view];
    } else if (view.startsWith('list:')) {
        const list = getListById(view.replace('list:', ''));
        title = list ? list.name : view;
    } else if (view.startsWith('tag:')) {
        const tag = getTagById(view.replace('tag:', ''));
        title = tag ? `标签: ${tag.name}` : view;
    }

    document.getElementById('current-view-title').textContent = title;

    hideDetailPanel();
    renderTaskList();
}

// ========== 事件绑定 ==========

function bindTaskCardEvents() {
    document.querySelectorAll('.task-card').forEach(card => {
        card.addEventListener('click', (e) => {
            if (e.target.closest('.task-checkbox')) return;

            const taskId = card.dataset.taskId;
            const task = state.tasks.find(t => t.id === taskId);
            if (task) {
                showDetailPanel(task);
            }
        });
    });

    document.querySelectorAll('.task-checkbox input').forEach(checkbox => {
        checkbox.addEventListener('change', (e) => {
            e.stopPropagation();
            const taskId = e.target.closest('.task-card').dataset.taskId;
            toggleTaskComplete(taskId);
            renderTaskList();
            renderSidebar();

            if (state.selectedTaskId === taskId) {
                const task = state.tasks.find(t => t.id === taskId);
                if (task) showDetailPanel(task);
            }
        });
    });
}

function initEventListeners() {
    // 添加任务
    const addInput = document.getElementById('add-task-input');
    addInput.addEventListener('keydown', (e) => {
        if (e.key === 'Enter' && addInput.value.trim()) {
            addTask(addInput.value);
            addInput.value = '';
            renderTaskList();
            renderSidebar();
            showToast('任务添加成功');
        }
    });

    // 导航点击
    document.querySelectorAll('.nav-item[data-view]').forEach(item => {
        item.addEventListener('click', () => {
            switchView(item.dataset.view);
        });
    });

    // 关闭详情面板
    document.getElementById('btn-close-detail').addEventListener('click', hideDetailPanel);

    // 详情面板 - 标题
    document.getElementById('detail-title').addEventListener('blur', (e) => {
        if (state.selectedTaskId) {
            updateTask(state.selectedTaskId, { title: e.target.value });
            renderTaskList();
        }
    });

    // 详情面板 - 截止日期
    document.getElementById('detail-due-date').addEventListener('change', (e) => {
        if (state.selectedTaskId) {
            updateTask(state.selectedTaskId, { dueDate: e.target.value || null });
            updateDueStatus(e.target.value);
            renderTaskList();
            renderSidebar();
        }
    });

    // 详情面板 - 优先级
    document.querySelectorAll('.priority-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            if (state.selectedTaskId) {
                const priority = btn.dataset.priority;
                updateTask(state.selectedTaskId, { priority });
                document.querySelectorAll('.priority-btn').forEach(b => {
                    b.classList.toggle('active', b === btn);
                });
                renderTaskList();
            }
        });
    });

    // 详情面板 - 备注
    document.getElementById('detail-notes').addEventListener('blur', (e) => {
        if (state.selectedTaskId) {
            updateTask(state.selectedTaskId, { notes: e.target.value });
        }
    });

    // 详情面板 - 清单选择器
    document.getElementById('detail-list-selector').addEventListener('click', (e) => {
        showListPopover(e.currentTarget);
    });

    // 删除任务按钮
    document.getElementById('btn-delete-task').addEventListener('click', showDeleteModal);

    // 删除确认弹窗
    document.getElementById('btn-cancel-delete').addEventListener('click', hideDeleteModal);
    document.getElementById('btn-confirm-delete').addEventListener('click', () => {
        if (state.selectedTaskId) {
            deleteTask(state.selectedTaskId);
            hideDeleteModal();
            renderTaskList();
            renderSidebar();
            showToast('任务已删除');
        }
    });

    // 已完成区块折叠
    document.getElementById('completed-header').addEventListener('click', (e) => {
        const header = e.currentTarget;
        const list = document.getElementById('completed-tasks');
        header.classList.toggle('collapsed');
        list.classList.toggle('collapsed');
    });

    // 新建清单按钮
    document.getElementById('btn-add-list').addEventListener('click', () => {
        showListModal();
    });

    // 清单弹窗
    document.getElementById('btn-cancel-list').addEventListener('click', hideListModal);
    document.getElementById('btn-save-list').addEventListener('click', () => {
        const name = document.getElementById('list-name-input').value.trim();
        const color = document.querySelector('#list-color-picker .color-option.active').dataset.color;

        if (!name) {
            showToast('请输入清单名称', 'error');
            return;
        }

        if (state.editingListId) {
            updateList(state.editingListId, { name, color });
            showToast('清单已更新');
        } else {
            addList(name, color);
            showToast('清单创建成功');
        }

        hideListModal();
        renderSidebar();
    });

    // 清单颜色选择
    document.querySelectorAll('#list-color-picker .color-option').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('#list-color-picker .color-option').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
        });
    });

    // 新建标签按钮
    document.getElementById('btn-add-tag').addEventListener('click', () => {
        showTagModal();
    });

    // 标签弹窗
    document.getElementById('btn-cancel-tag').addEventListener('click', hideTagModal);
    document.getElementById('btn-save-tag').addEventListener('click', () => {
        const name = document.getElementById('tag-name-input').value.trim();
        const color = document.querySelector('#tag-color-picker .color-option.active').dataset.color;

        if (!name) {
            showToast('请输入标签名称', 'error');
            return;
        }

        if (state.editingTagId) {
            updateTag(state.editingTagId, { name, color });
            showToast('标签已更新');
        } else {
            addTag(name, color);
            showToast('标签创建成功');
        }

        hideTagModal();
        renderSidebar();

        // 如果详情面板打开，刷新标签
        if (state.selectedTaskId) {
            const task = state.tasks.find(t => t.id === state.selectedTaskId);
            if (task) renderDetailTags(task);
        }
    });

    // 标签颜色选择
    document.querySelectorAll('#tag-color-picker .color-option').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('#tag-color-picker .color-option').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
        });
    });

    // 标签弹出层 - 创建新标签
    document.getElementById('btn-create-tag-in-popover').addEventListener('click', () => {
        hideTagPopover();
        showTagModal();
    });

    // 关闭弹出层
    document.getElementById('btn-close-tag-popover').addEventListener('click', hideTagPopover);
    document.getElementById('btn-close-list-popover').addEventListener('click', hideListPopover);

    // 右键菜单操作
    document.querySelectorAll('.context-menu-item').forEach(item => {
        item.addEventListener('click', () => {
            const action = item.dataset.action;
            const { type, id } = state.contextMenuTarget || {};

            if (!type || !id) return;

            if (action === 'edit') {
                if (type === 'list') {
                    showListModal(id);
                } else if (type === 'tag') {
                    showTagModal(id);
                }
            } else if (action === 'delete') {
                if (type === 'list') {
                    if (deleteList(id)) {
                        showToast('清单已删除');
                        if (state.currentView === `list:${id}`) {
                            switchView('today');
                        }
                        renderSidebar();
                    }
                } else if (type === 'tag') {
                    if (deleteTag(id)) {
                        showToast('标签已删除');
                        if (state.currentView === `tag:${id}`) {
                            switchView('today');
                        }
                        renderSidebar();
                        renderTaskList();
                    }
                }
            }

            hideContextMenu();
        });
    });

    // 点击其他地方关闭弹出层和菜单
    document.addEventListener('click', (e) => {
        // 关闭右键菜单
        if (!e.target.closest('.context-menu') && !e.target.closest('[data-context-type]')) {
            hideContextMenu();
        }

        // 关闭标签弹出层
        if (!e.target.closest('#tag-popover') && !e.target.closest('#btn-add-task-tag')) {
            hideTagPopover();
        }

        // 关闭清单弹出层
        if (!e.target.closest('#list-popover') && !e.target.closest('#detail-list-selector')) {
            hideListPopover();
        }
    });

    // 弹窗背景点击关闭
    document.querySelectorAll('.modal-backdrop').forEach(backdrop => {
        backdrop.addEventListener('click', () => {
            const modalId = backdrop.dataset.close;
            if (modalId) {
                document.getElementById(modalId).classList.add('hidden');
            } else {
                hideDeleteModal();
            }
        });
    });

    // V1.3 数据备份功能
    document.getElementById('btn-export-data').addEventListener('click', () => {
        exportData();
    });

    document.getElementById('btn-import-data').addEventListener('click', () => {
        document.getElementById('import-file-input').click();
    });

    document.getElementById('import-file-input').addEventListener('change', (e) => {
        const file = e.target.files[0];
        if (file) {
            importData(file);
        }
        // 清空文件输入，允许重复选择同一文件
        e.target.value = '';
    });

    // 键盘快捷键
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            hideContextMenu();
            hideTagPopover();
            hideListPopover();

            if (!document.getElementById('delete-modal').classList.contains('hidden')) {
                hideDeleteModal();
            } else if (!document.getElementById('list-modal').classList.contains('hidden')) {
                hideListModal();
            } else if (!document.getElementById('tag-modal').classList.contains('hidden')) {
                hideTagModal();
            } else if (state.selectedTaskId) {
                hideDetailPanel();
            }
        }

        if ((e.metaKey || e.ctrlKey) && e.key === 'n') {
            e.preventDefault();
            addInput.focus();
        }
    });
}

// ========== 应用初始化 ==========

function init() {
    loadData();
    initEventListeners();
    renderSidebar();
    renderTaskList();

    console.log('✅ Todo 应用 V1.3 初始化完成');
}

document.addEventListener('DOMContentLoaded', init);
