-- Create app_role enum for role-based access control
CREATE TYPE public.app_role AS ENUM ('super_admin', 'participant', 'volunteer', 'judge');

-- Create teams table
CREATE TABLE public.teams (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  team_name TEXT NOT NULL,
  team_external_id TEXT UNIQUE,
  table_number TEXT,
  total_score NUMERIC DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on teams
ALTER TABLE public.teams ENABLE ROW LEVEL SECURITY;

-- Create profiles table (linked to auth.users)
CREATE TABLE public.profiles (
  id UUID NOT NULL PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  team_id UUID REFERENCES public.teams(id) ON DELETE SET NULL,
  qr_token UUID NOT NULL DEFAULT gen_random_uuid() UNIQUE,
  is_inside_venue BOOLEAN DEFAULT false,
  last_scan_timestamp TIMESTAMP WITH TIME ZONE,
  tshirt_size TEXT,
  dietary_restrictions TEXT,
  checked_in_day1 BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on profiles
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Create user_roles table (separate from profiles for security)
CREATE TABLE public.user_roles (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role app_role NOT NULL DEFAULT 'participant',
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE (user_id, role)
);

-- Enable RLS on user_roles
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

-- Create attendance_logs table
CREATE TABLE public.attendance_logs (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  scan_type TEXT NOT NULL CHECK (scan_type IN ('ENTRY', 'EXIT')),
  scanned_by_user_id UUID REFERENCES public.profiles(id),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on attendance_logs
ALTER TABLE public.attendance_logs ENABLE ROW LEVEL SECURITY;

-- Create meal_sessions table
CREATE TABLE public.meal_sessions (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  meal_type TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  start_time TIMESTAMP WITH TIME ZONE,
  end_time TIMESTAMP WITH TIME ZONE,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on meal_sessions
ALTER TABLE public.meal_sessions ENABLE ROW LEVEL SECURITY;

-- Create meal_transactions table
CREATE TABLE public.meal_transactions (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  meal_type TEXT NOT NULL,
  scanned_by_user_id UUID REFERENCES public.profiles(id),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE (user_id, meal_type)
);

-- Enable RLS on meal_transactions
ALTER TABLE public.meal_transactions ENABLE ROW LEVEL SECURITY;

-- Create judge_scores table
CREATE TABLE public.judge_scores (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  judge_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  team_id UUID NOT NULL REFERENCES public.teams(id) ON DELETE CASCADE,
  round_name TEXT NOT NULL DEFAULT 'Round 1',
  score_innovation INTEGER DEFAULT 0 CHECK (score_innovation >= 0 AND score_innovation <= 10),
  score_feasibility INTEGER DEFAULT 0 CHECK (score_feasibility >= 0 AND score_feasibility <= 10),
  score_code_quality INTEGER DEFAULT 0 CHECK (score_code_quality >= 0 AND score_code_quality <= 10),
  score_presentation INTEGER DEFAULT 0 CHECK (score_presentation >= 0 AND score_presentation <= 10),
  total_score INTEGER GENERATED ALWAYS AS (score_innovation + score_feasibility + score_code_quality + score_presentation) STORED,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE (judge_id, team_id, round_name)
);

-- Enable RLS on judge_scores
ALTER TABLE public.judge_scores ENABLE ROW LEVEL SECURITY;

-- Create judge_team_assignments table
CREATE TABLE public.judge_team_assignments (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  judge_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  team_id UUID NOT NULL REFERENCES public.teams(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE (judge_id, team_id)
);

-- Enable RLS on judge_team_assignments
ALTER TABLE public.judge_team_assignments ENABLE ROW LEVEL SECURITY;

-- Create queries table for helpdesk
CREATE TABLE public.queries (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  team_id UUID REFERENCES public.teams(id) ON DELETE SET NULL,
  category TEXT NOT NULL CHECK (category IN ('Wifi', 'Bug', 'Mentor', 'Logistics', 'Other')),
  title TEXT NOT NULL,
  description TEXT,
  status TEXT NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'IN_PROGRESS', 'RESOLVED')),
  admin_notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on queries
ALTER TABLE public.queries ENABLE ROW LEVEL SECURITY;

-- Create security definer function to check roles
CREATE OR REPLACE FUNCTION public.has_role(_user_id UUID, _role app_role)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.user_roles
    WHERE user_id = _user_id
      AND role = _role
  )
$$;

-- Create security definer function to get user role
CREATE OR REPLACE FUNCTION public.get_user_role(_user_id UUID)
RETURNS app_role
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT role FROM public.user_roles WHERE user_id = _user_id LIMIT 1
$$;

-- RLS Policies for teams
CREATE POLICY "Anyone can view teams" ON public.teams FOR SELECT USING (true);
CREATE POLICY "Admins can manage teams" ON public.teams FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));

-- RLS Policies for profiles
CREATE POLICY "Users can view their own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Admins can view all profiles" ON public.profiles FOR SELECT USING (public.has_role(auth.uid(), 'super_admin'));
CREATE POLICY "Volunteers can view profiles for scanning" ON public.profiles FOR SELECT USING (public.has_role(auth.uid(), 'volunteer'));
CREATE POLICY "Judges can view profiles" ON public.profiles FOR SELECT USING (public.has_role(auth.uid(), 'judge'));
CREATE POLICY "Users can update their own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Admins can manage all profiles" ON public.profiles FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));

-- RLS Policies for user_roles
CREATE POLICY "Users can view their own roles" ON public.user_roles FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Admins can manage all roles" ON public.user_roles FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));

-- RLS Policies for attendance_logs
CREATE POLICY "Admins can manage attendance logs" ON public.attendance_logs FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));
CREATE POLICY "Volunteers can insert attendance logs" ON public.attendance_logs FOR INSERT WITH CHECK (public.has_role(auth.uid(), 'volunteer'));
CREATE POLICY "Users can view their own attendance" ON public.attendance_logs FOR SELECT USING (auth.uid() = user_id);

-- RLS Policies for meal_sessions
CREATE POLICY "Anyone can view meal sessions" ON public.meal_sessions FOR SELECT USING (true);
CREATE POLICY "Admins can manage meal sessions" ON public.meal_sessions FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));

-- RLS Policies for meal_transactions
CREATE POLICY "Admins can manage meal transactions" ON public.meal_transactions FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));
CREATE POLICY "Volunteers can insert meal transactions" ON public.meal_transactions FOR INSERT WITH CHECK (public.has_role(auth.uid(), 'volunteer'));
CREATE POLICY "Users can view their own meals" ON public.meal_transactions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Volunteers can view meal transactions" ON public.meal_transactions FOR SELECT USING (public.has_role(auth.uid(), 'volunteer'));

-- RLS Policies for judge_scores
CREATE POLICY "Judges can manage their own scores" ON public.judge_scores FOR ALL USING (auth.uid() = judge_id);
CREATE POLICY "Admins can manage all scores" ON public.judge_scores FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));
CREATE POLICY "Anyone can view scores" ON public.judge_scores FOR SELECT USING (true);

-- RLS Policies for judge_team_assignments
CREATE POLICY "Judges can view their assignments" ON public.judge_team_assignments FOR SELECT USING (auth.uid() = judge_id);
CREATE POLICY "Admins can manage assignments" ON public.judge_team_assignments FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));

-- RLS Policies for queries
CREATE POLICY "Users can view their own queries" ON public.queries FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create queries" ON public.queries FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Admins can manage all queries" ON public.queries FOR ALL USING (public.has_role(auth.uid(), 'super_admin'));

-- Create function to handle new user registration
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, name, email)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'name', NEW.email),
    NEW.email
  );
  
  INSERT INTO public.user_roles (user_id, role)
  VALUES (NEW.id, 'participant');
  
  RETURN NEW;
END;
$$;

-- Create trigger for new user registration
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Create function to update timestamps
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- Create triggers for updated_at
CREATE TRIGGER update_teams_updated_at BEFORE UPDATE ON public.teams FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_judge_scores_updated_at BEFORE UPDATE ON public.judge_scores FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_queries_updated_at BEFORE UPDATE ON public.queries FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- Insert default meal sessions
INSERT INTO public.meal_sessions (meal_type, display_name) VALUES
  ('BREAKFAST_D1', 'Breakfast - Day 1'),
  ('LUNCH_D1', 'Lunch - Day 1'),
  ('DINNER_D1', 'Dinner - Day 1'),
  ('MIDNIGHT_SNACK', 'Midnight Snack'),
  ('BREAKFAST_D2', 'Breakfast - Day 2'),
  ('LUNCH_D2', 'Lunch - Day 2');

-- Enable realtime for key tables
ALTER PUBLICATION supabase_realtime ADD TABLE public.attendance_logs;
ALTER PUBLICATION supabase_realtime ADD TABLE public.meal_transactions;
ALTER PUBLICATION supabase_realtime ADD TABLE public.judge_scores;
ALTER PUBLICATION supabase_realtime ADD TABLE public.queries;