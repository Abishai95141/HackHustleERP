import { Link } from 'react-router-dom';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Zap, QrCode, Users, Trophy, Utensils, HelpCircle, Shield, ArrowRight } from 'lucide-react';

export default function Index() {
  const features = [
    { icon: QrCode, title: 'QR Access Control', description: 'Secure venue entry/exit tracking with QR codes' },
    { icon: Utensils, title: 'Food Management', description: 'Digital meal tokens prevent double-claiming' },
    { icon: Trophy, title: 'Live Judging', description: 'Real-time scoring and leaderboards' },
    { icon: HelpCircle, title: 'Helpdesk', description: 'Query system for participant support' },
    { icon: Users, title: 'Team Management', description: 'Bulk import and team organization' },
    { icon: Shield, title: 'Role-Based Access', description: 'Secure access for admins, volunteers, judges' },
  ];

  return (
    <div className="min-h-screen bg-background">
      {/* Hero Section */}
      <header className="relative overflow-hidden">
        <div className="absolute inset-0 bg-gradient-hero opacity-10" />
        <nav className="relative container mx-auto px-6 py-4 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <Zap className="h-8 w-8 text-primary" />
            <span className="text-2xl font-bold gradient-text">HackHub</span>
          </div>
          <div className="flex gap-3">
            <Link to="/leaderboard">
              <Button variant="ghost">Leaderboard</Button>
            </Link>
            <Link to="/auth">
              <Button>Sign In</Button>
            </Link>
          </div>
        </nav>

        <div className="relative container mx-auto px-6 py-24 text-center">
          <h1 className="text-5xl md:text-6xl font-bold mb-6">
            <span className="gradient-text">Complete Hackathon</span>
            <br />
            <span className="text-foreground">Management Platform</span>
          </h1>
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto mb-8">
            QR-based access control, digital food tokens, live judging, and real-time analytics. 
            Everything you need to run a successful hackathon.
          </p>
          <div className="flex gap-4 justify-center">
            <Link to="/auth">
              <Button size="lg" className="gap-2">
                Get Started <ArrowRight className="h-4 w-4" />
              </Button>
            </Link>
            <Link to="/leaderboard">
              <Button size="lg" variant="outline">
                View Leaderboard
              </Button>
            </Link>
          </div>
        </div>
      </header>

      {/* Features Grid */}
      <section className="container mx-auto px-6 py-20">
        <h2 className="text-3xl font-bold text-center mb-12">Everything You Need</h2>
        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
          {features.map((feature) => (
            <Card key={feature.title} className="group hover:shadow-lg transition-shadow">
              <CardContent className="p-6">
                <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4 group-hover:bg-primary/20 transition-colors">
                  <feature.icon className="h-6 w-6 text-primary" />
                </div>
                <h3 className="text-lg font-semibold mb-2">{feature.title}</h3>
                <p className="text-muted-foreground">{feature.description}</p>
              </CardContent>
            </Card>
          ))}
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-border py-8">
        <div className="container mx-auto px-6 text-center text-muted-foreground">
          <p>© 2024 HackHub. Built for hackathons.</p>
        </div>
      </footer>
    </div>
  );
}
