import express from 'express';
import helmet from 'helmet';
import { pool } from './config/db.js';
import tasksRouter from './routes/tasks.js';

const app = express();
const port = Number(process.env.PORT || 5000);

app.disable('x-powered-by');
app.use(helmet());
app.use(express.json({ limit: '32kb' }));

app.get('/api/health', async (_req, res) => {
  try {
    await pool.query('SELECT 1');
    res.status(200).json({ status: 'ok', database: 'connected' });
  } catch {
    res.status(503).json({ status: 'unavailable', database: 'disconnected' });
  }
});

app.use('/api/tasks', tasksRouter);

app.use((error, _req, res, _next) => {
  console.error(error.message);
  res.status(500).json({ error: 'internal server error' });
});

const server = app.listen(port, '0.0.0.0', () => {
  console.log(`API listening on ${port}`);
});

async function shutdown(signal) {
  console.log(`${signal} received; shutting down`);
  server.close(async () => {
    await pool.end();
    process.exit(0);
  });
  setTimeout(() => process.exit(1), 10000).unref();
}
process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));
