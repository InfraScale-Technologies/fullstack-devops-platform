import { useEffect, useState } from 'react';

const API = '/api';

export default function App() {
  const [tasks, setTasks] = useState([]);
  const [title, setTitle] = useState('');
  const [status, setStatus] = useState('Loading API…');
  const [error, setError] = useState('');

  async function loadTasks() {
    try {
      const response = await fetch(`${API}/tasks`);
      if (!response.ok) throw new Error(`API returned ${response.status}`);
      setTasks(await response.json());
      setStatus('API connected');
      setError('');
    } catch (err) {
      setStatus('API unavailable');
      setError(err.message);
    }
  }

  useEffect(() => { loadTasks(); }, []);

  async function addTask(event) {
    event.preventDefault();
    if (!title.trim()) return;
    try {
      const response = await fetch(`${API}/tasks`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ title: title.trim() })
      });
      if (!response.ok) throw new Error('Could not create task');
      setTitle('');
      await loadTasks();
    } catch (err) { setError(err.message); }
  }

  async function toggleTask(task) {
    try {
      const response = await fetch(`${API}/tasks/${task.id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ completed: !task.completed })
      });
      if (!response.ok) throw new Error('Could not update task');
      await loadTasks();
    } catch (err) { setError(err.message); }
  }

  async function deleteTask(id) {
    try {
      const response = await fetch(`${API}/tasks/${id}`, { method: 'DELETE' });
      if (!response.ok) throw new Error('Could not delete task');
      await loadTasks();
    } catch (err) { setError(err.message); }
  }

  return (
    <main className="shell">
      <header>
        <div className="eyebrow">AWS · DOCKER · KUBERNETES · HELM</div>
        <h1>DevOps Task Board</h1>
        <p>A small full-stack app to demonstrate an automated cloud platform.</p>
        <span className={`status ${error ? 'bad' : ''}`}>{status}</span>
      </header>

      <section className="panel">
        <h2>Tasks</h2>
        <form onSubmit={addTask}>
          <input value={title} onChange={e => setTitle(e.target.value)}
            placeholder="Add a task…" maxLength="180" aria-label="Task title" />
          <button type="submit">Add task</button>
        </form>
        {error && <p className="error">{error}</p>}
        {tasks.length === 0 ? <p className="empty">No tasks yet. Add your first task.</p> :
          <ul>{tasks.map(task => (
            <li key={task.id}>
              <label className={task.completed ? 'done' : ''}>
                <input type="checkbox" checked={task.completed}
                  onChange={() => toggleTask(task)} />
                {task.title}
              </label>
              <button className="delete" onClick={() => deleteTask(task.id)}>Delete</button>
            </li>
          ))}</ul>}
      </section>
      <footer>React frontend · Node.js REST API · PostgreSQL</footer>
    </main>
  );
}
