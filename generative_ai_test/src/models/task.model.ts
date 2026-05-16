export type TaskStatus = 'pending' | 'in_progress' | 'completed';

export const VALID_STATUSES: TaskStatus[] = ['pending', 'in_progress', 'completed'];

export interface Task {
  id: string;
  title: string;
  description: string;
  status: TaskStatus;
  due_date: string | null;
  user_id: string;
  created_at: string;
  updated_at: string;
}

export const taskStore: Task[] = [];
