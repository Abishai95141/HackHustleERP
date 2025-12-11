import { useAuth } from '@/hooks/useAuth';
import { QRCodeDisplay } from '@/components/QRCodeDisplay';
import { StatCard } from '@/components/StatCard';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Users, Trophy, HelpCircle, LogOut, Zap } from 'lucide-react';
import { Link } from 'react-router-dom';

export default function Dashboard() {
  const { profile, signOut } = useAuth();

  if (!profile) {
    return <div className="flex items-center justify-center min-h-screen">Loading...</div>;
  }

  return (
    <div className="min-h-screen bg-background">
      <header className="border-b border-border bg-card">
        <div className="container mx-auto px-4 py-4 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <Zap className="h-6 w-6 text-primary" />
            <span className="text-xl font-bold">HackHub</span>
          </div>
          <Button variant="ghost" onClick={signOut}>
            <LogOut className="h-4 w-4 mr-2" />
            Sign Out
          </Button>
        </div>
      </header>

      <main className="container mx-auto px-4 py-8">
        <div className="mb-8">
          <h1 className="text-3xl font-bold mb-2">Welcome, {profile.name}!</h1>
          <p className="text-muted-foreground">Your participant dashboard</p>
        </div>

        <div className="grid lg:grid-cols-3 gap-8">
          <div className="lg:col-span-2 space-y-6">
            {/* Stats */}
            <div className="grid sm:grid-cols-2 gap-4">
              <StatCard
                title="Team"
                value={profile.team?.team_name || 'No Team'}
                icon={<Users className="h-5 w-5" />}
                variant="primary"
              />
              <StatCard
                title="Venue Status"
                value={profile.is_inside_venue ? 'Inside' : 'Outside'}
                subtitle={profile.is_inside_venue ? 'Checked in' : 'Not checked in'}
                variant={profile.is_inside_venue ? 'success' : 'default'}
              />
            </div>

            {/* Quick Actions */}
            <Card>
              <CardHeader>
                <CardTitle>Quick Actions</CardTitle>
              </CardHeader>
              <CardContent className="grid sm:grid-cols-2 gap-4">
                <Link to="/leaderboard">
                  <Button variant="outline" className="w-full justify-start">
                    <Trophy className="h-4 w-4 mr-2" />
                    View Leaderboard
                  </Button>
                </Link>
                <Link to="/queries">
                  <Button variant="outline" className="w-full justify-start">
                    <HelpCircle className="h-4 w-4 mr-2" />
                    Raise a Query
                  </Button>
                </Link>
              </CardContent>
            </Card>

            {/* Profile Info */}
            <Card>
              <CardHeader>
                <CardTitle>Your Details</CardTitle>
              </CardHeader>
              <CardContent className="space-y-3">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Email</span>
                  <span className="font-medium">{profile.email}</span>
                </div>
                {profile.phone && (
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Phone</span>
                    <span className="font-medium">{profile.phone}</span>
                  </div>
                )}
                {profile.tshirt_size && (
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">T-Shirt Size</span>
                    <span className="font-medium">{profile.tshirt_size}</span>
                  </div>
                )}
                {profile.dietary_restrictions && (
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Dietary</span>
                    <span className="font-medium">{profile.dietary_restrictions}</span>
                  </div>
                )}
              </CardContent>
            </Card>
          </div>

          {/* QR Code */}
          <div>
            <QRCodeDisplay qrToken={profile.qr_token} name={profile.name} />
          </div>
        </div>
      </main>
    </div>
  );
}
