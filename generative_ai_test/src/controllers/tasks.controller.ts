import { Request, Response } from 'express';
import { randomUUID } from 'crypto';
import { taskStore, VALID_STATUSES, Task } from '../models/task.model';

export function listTasks(req: Request, res: Response): void {
  const userId = res.locals.userId as string;
  const userTasks = taskStore.filter((task) => task.user_id === userId);
  res.json(userTasks);
}

export function getTask(req: Request, res: Response): void {
  const userId = res.locals.userId as string;
  const task = taskStore.find(
    (t) => t.id === req.params.id && t.user_id === userId
  );

  if (!task) {
    res.status(404).json({ error: 'Task not found' });
    return;
  }

  res.json(task);
}

export function createTask(req: Request, res: Response): void {
  const userId = res.locals.userId as string;
  const { title, description, status = 'pending', due_date } = req.body;

  if (!title || typeof title !== 'string' || title.trim() === '') {
    res.status(400).json({ error: 'title is required' });
    return;
  }

  if (!VALID_STATUSES.includes(status)) {
    res.status(400).json({
      error: `status must be one of: ${VALID_STATUSES.join(', ')}`,
    });
    return;
  }

  const task: Task = {
    id: randomUUID(),
    title: title.trim(),
    description: description ?? '',
    status,
    due_date: due_date ?? null,
    user_id: userId,
    created_at: new Date().toISOString(),
    updated_at: new Date().toISOString(),
  };

  taskStore.push(task);
  res.status(201).json(task);
}

export function updateTask(req: Request, res: Response): void {
  const userId = res.locals.userId as string;
  const taskIndex = taskStore.findIndex(
    (t) => t.id === req.params.id && t.user_id === userId
  );

  if (taskIndex === -1) {
    res.status(404).json({ error: 'Task not found' });
    return;
  }

  const { title, description, status, due_date } = req.body;

  if (title !== undefined && (typeof title !== 'string' || title.trim() === '')) {
    res.status(400).json({ error: 'title must be a non-empty string' });
    return;
  }

  if (status !== undefined && !VALID_STATUSES.includes(status)) {
    res.status(400).json({
      error: `status must be one of: ${VALID_STATUSES.join(', ')}`,
    });
    return;
  }

  const existingTask = taskStore[taskIndex];
  const updatedTask: Task = {
    ...existingTask,
    title: title !== undefined ? title.trim() : existingTask.title,
    description: description !== undefined ? description : existingTask.description,
    status: status !== undefined ? status : existingTask.status,
    due_date: due_date !== undefined ? due_date : existingTask.due_date,
    updated_at: new Date().toISOString(),
  };

  taskStore[taskIndex] = updatedTask;
  res.json(updatedTask);
}

export function deleteTask(req: Request, res: Response): void {
  const userId = res.locals.userId as string;
  const taskIndex = taskStore.findIndex(
    (t) => t.id === req.params.id && t.user_id === userId
  );

  if (taskIndex === -1) {
    res.status(404).json({ error: 'Task not found' });
    return;
  }

  taskStore.splice(taskIndex, 1);
  res.status(204).send();
}
