import { createClient } from '@supabase/supabase-js';

const DEFAULT_SUPABASE_URL = 'https://mpkmxhxvcoowemjfdhcu.supabase.co';
const DEFAULT_SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_xRojPFJsMudQbRXSvEjDvA_9CqUbC2K';

export const SUPABASE_URL = (import.meta.env.VITE_SUPABASE_URL || '').trim() || DEFAULT_SUPABASE_URL;
export const SUPABASE_PUBLISHABLE_KEY =
  (import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY || '').trim() || DEFAULT_SUPABASE_PUBLISHABLE_KEY;
export const EXAM_APP_URL =
  (import.meta.env.VITE_EXAM_APP_URL || '').trim() ||
  'https://kimman130gh.github.io/maetamwit-onet-cbt/';

export const isSupabaseConfigured = Boolean(SUPABASE_URL && SUPABASE_PUBLISHABLE_KEY);

export const supabase = createClient(
  SUPABASE_URL || 'https://placeholder.supabase.co',
  SUPABASE_PUBLISHABLE_KEY || 'placeholder',
  {
    auth: {
      persistSession: true,
      autoRefreshToken: true,
      storageKey: 'maetamwit_lms_teacher_auth_v1',
    },
  }
);
