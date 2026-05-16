import express from 'express';
import { requireAuth } from './middleware/auth.middleware';
import { errorHandler } from './middleware/error.middleware';
import tasksRouter from './routes/tasks.routes';

const app = express();

app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ status: 'ok' });
});

app.use('/tasks', requireAuth, tasksRouter);

app.use(errorHandler);

export default app;
