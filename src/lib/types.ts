export type AppRole = 'super_admin' | 'participant' | 'volunteer' | 'judge';

export interface Profile {
  id: string;
  name: string;
  email: string;
  phone: string | null;
  team_id: string | null;
  qr_token: string;
  is_inside_venue: boolean;
  last_scan_timestamp: string | null;
  tshirt_size: string | null;
  dietary_restrictions: string | null;
  checked_in_day1: boolean;
  created_at: string;
  updated_at: string;
  team?: Team | null;
}

export interface Team {
  id: string;
  team_name: string;
  team_external_id: string | null;
  table_number: string | null;
  total_score: number;
  created_at: string;
  updated_at: string;
  members?: Profile[];
}

export interface UserRole {
  id: string;
  user_id: string;
  role: AppRole;
  created_at: string;
}

export interface AttendanceLog {
  id: string;
  user_id: string;
  scan_type: 'ENTRY' | 'EXIT';
  scanned_by_user_id: string | null;
  created_at: string;
  profile?: Profile;
}

export interface MealSession {
  id: string;
  meal_type: string;
  display_name: string;
  start_time: string | null;
  end_time: string | null;
  is_active: boolean;
  created_at: string;
}

export interface MealTransaction {
  id: string;
  user_id: string;
  meal_type: string;
  scanned_by_user_id: string | null;
  created_at: string;
  profile?: Profile;
}

export interface JudgeScore {
  id: string;
  judge_id: string;
  team_id: string;
  round_name: string;
  score_innovation: number;
  score_feasibility: number;
  score_code_quality: number;
  score_presentation: number;
  total_score: number;
  created_at: string;
  updated_at: string;
  team?: Team;
}

export interface JudgeTeamAssignment {
  id: string;
  judge_id: string;
  team_id: string;
  created_at: string;
  team?: Team;
}

export interface Query {
  id: string;
  user_id: string;
  team_id: string | null;
  category: 'Wifi' | 'Bug' | 'Mentor' | 'Logistics' | 'Other';
  title: string;
  description: string | null;
  status: 'OPEN' | 'IN_PROGRESS' | 'RESOLVED';
  admin_notes: string | null;
  created_at: string;
  updated_at: string;
  profile?: Profile;
  team?: Team | null;
}

export interface ScanResult {
  success: boolean;
  message: string;
  profile?: Profile;
  scanType?: 'ENTRY' | 'EXIT' | 'MEAL';
}
