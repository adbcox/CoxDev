import type { ReactNode } from "react";
import { cn } from "@/lib/cn";
import { Container } from "@/components/ui/container";

export function PageHeader({
  left,
  center,
  right,
  className,
}: {
  left?: ReactNode;
  center?: ReactNode;
  right?: ReactNode;
  className?: string;
}) {
  return (
    <header className={cn("border-b", className)}>
      <Container className="py-4">
        <div className="grid grid-cols-3 items-center gap-3">
          <div className="min-w-0">{left}</div>
          <div className="min-w-0 text-center">{center}</div>
          <div className="flex min-w-0 justify-end">{right}</div>
        </div>
      </Container>
    </header>
  );
}
