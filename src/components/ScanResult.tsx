import { CheckCircle2, XCircle, User, Users } from 'lucide-react';
import { Card, CardContent } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import type { ScanResult as ScanResultType } from '@/lib/types';

interface ScanResultProps {
  result: ScanResultType;
  onDismiss: () => void;
}

export function ScanResult({ result, onDismiss }: ScanResultProps) {
  const isSuccess = result.success;

  return (
    <Card
      className={`w-full max-w-md mx-auto overflow-hidden animate-scale-in ${
        isSuccess 
          ? 'bg-gradient-scanner-success text-success-foreground' 
          : 'bg-gradient-scanner-error text-destructive-foreground'
      }`}
    >
      <CardContent className="p-8 text-center">
        <div className="mb-6">
          {isSuccess ? (
            <CheckCircle2 className="w-24 h-24 mx-auto animate-pulse" />
          ) : (
            <XCircle className="w-24 h-24 mx-auto" />
          )}
        </div>

        <h2 className="text-2xl font-bold mb-2">
          {isSuccess ? 'Success!' : 'Error'}
        </h2>
        
        <p className="text-lg mb-4 opacity-90">{result.message}</p>

        {result.profile && (
          <div className="bg-card/20 backdrop-blur-sm rounded-lg p-4 mb-6 text-left">
            <div className="flex items-center gap-3 mb-2">
              <User className="w-5 h-5" />
              <span className="font-semibold">{result.profile.name}</span>
            </div>
            {result.profile.team && (
              <div className="flex items-center gap-3">
                <Users className="w-5 h-5" />
                <span>{result.profile.team.team_name}</span>
              </div>
            )}
          </div>
        )}

        <Button
          onClick={onDismiss}
          variant="secondary"
          className="w-full bg-card/30 hover:bg-card/40 text-inherit border-0"
          size="lg"
        >
          Scan Next
        </Button>
      </CardContent>
    </Card>
  );
}
