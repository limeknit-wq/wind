import { useEffect, useState } from 'react';
import { FormInput, FormSelect, FormDate } from '../../../../components/shared/FormField';
import { PlusIcon, TrashIcon } from '../../../../components/shared/icons';
import { groupwareApi, type TodoItem } from '../../../../api/11_groupware';
import './todo.css';

const PRIORITY_OPTIONS = [
  { label: '보통', value: '보통' },
  { label: '높음', value: '높음' },
  { label: '긴급', value: '긴급' },
];

const STATUS_FILTERS = ['전체', '미완료', '완료'] as const;

export default function Todo() {
  const [items, setItems] = useState<TodoItem[]>([]);
  const [statusFilter, setStatusFilter] = useState<string>('전체');

  // 추가 입력 상태
  const [newTitle, setNewTitle] = useState('');
  const [newDue, setNewDue] = useState('');
  const [newPriority, setNewPriority] = useState(PRIORITY_OPTIONS[0].value);

  const fetchTodos = () => {
    const status = statusFilter === '미완료' ? 'open' : statusFilter === '완료' ? 'done' : undefined;
    groupwareApi.getTodos({ status })
      .then((res) => {
        const list = res.data as any;
        setItems(Array.isArray(list) ? list : (list?.content ?? []));
      })
      .catch(() => setItems([]));
  };

  useEffect(() => {
    fetchTodos();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [statusFilter]);

  const handleAdd = () => {
    if (!newTitle.trim()) { window.alert('할일 내용을 입력하세요.'); return; }
    const optimistic: TodoItem = {
      id: `tmp-${Date.now()}`,
      title: newTitle.trim(),
      dueDate: newDue || undefined,
      priority: newPriority,
      completed: false,
    };
    // 낙관적 추가 (백엔드 미가동에도 화면 동작 유지)
    setItems((prev) => [optimistic, ...prev]);
    setNewTitle(''); setNewDue('');
    groupwareApi.addTodo({ title: optimistic.title, dueDate: optimistic.dueDate, priority: optimistic.priority })
      .then(() => fetchTodos())
      .catch(() => { /* 서버 미가동: 낙관적 항목 유지 */ });
  };

  const handleToggle = (item: TodoItem) => {
    const next = !item.completed;
    setItems((prev) => prev.map((it) => (it.id === item.id ? { ...it, completed: next } : it)));
    groupwareApi.updateTodo(item.id, { completed: next }).catch(() => { /* 무시: 화면 상태 반영됨 */ });
  };

  const handleDelete = (item: TodoItem) => {
    setItems((prev) => prev.filter((it) => it.id !== item.id));
    groupwareApi.deleteTodo(item.id).catch(() => { /* 무시 */ });
  };

  const visible = items.filter((it) =>
    statusFilter === '전체' ? true : statusFilter === '완료' ? !!it.completed : !it.completed,
  );

  const priorityClass = (p?: string) =>
    p === '긴급' ? 'todo-pri todo-pri-urgent' : p === '높음' ? 'todo-pri todo-pri-high' : 'todo-pri';

  return (
    <div className="page-content">
      <div className="filter-area-wrap">
        <div className="filter-area">
          <div className="todo-add-row">
            <FormInput value={newTitle} onChange={setNewTitle} width={300} placeholder="할일을 입력하세요." />
            <FormDate value={newDue} onChange={setNewDue} width={160} />
            <FormSelect value={newPriority} onChange={setNewPriority} options={PRIORITY_OPTIONS} width={100} />
            <button type="button" className="btn btn-sm btn-primary" onClick={handleAdd}>
              <PlusIcon /> 추가
            </button>
          </div>
        </div>
      </div>

      <div className="toggle-tabs mt-1">
        {STATUS_FILTERS.map((s) => (
          <button
            key={s}
            type="button"
            className={`btn btn-sm${statusFilter === s ? ' btn-primary' : ''}`}
            onClick={() => setStatusFilter(s)}
          >
            {s}
          </button>
        ))}
      </div>

      <div className="section-title mt-1">
        <span>할일 목록</span>
        <span className="record-count">[총 {visible.length} 건]</span>
      </div>

      <ul className="todo-list">
        {visible.length === 0 ? (
          <li className="todo-empty">등록된 할일이 없습니다.</li>
        ) : (
          visible.map((it) => (
            <li key={it.id} className={`todo-item${it.completed ? ' todo-done' : ''}`}>
              <label className="todo-check">
                <input type="checkbox" checked={!!it.completed} onChange={() => handleToggle(it)} />
              </label>
              <span className="todo-title">{it.title}</span>
              {it.priority && <span className={priorityClass(it.priority)}>{it.priority}</span>}
              {it.dueDate && <span className="todo-due">~{it.dueDate}</span>}
              <button type="button" className="btn btn-sm btn-danger" onClick={() => handleDelete(it)} aria-label="할일 삭제">
                <TrashIcon size={14} />
              </button>
            </li>
          ))
        )}
      </ul>
    </div>
  );
}
