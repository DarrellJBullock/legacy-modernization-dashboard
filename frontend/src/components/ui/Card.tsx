import { clsx } from "clsx";
import type { ReactNode } from "react";

interface CardProps {
  children: ReactNode;
  className?: string;
  title?: string;
  subtitle?: string;
  actions?: ReactNode;
  icon?: ReactNode;
}

export function Card({ children, className, title, subtitle, actions, icon }: CardProps) {
  return (
    <div className={clsx("glass-panel p-5", className)}>
      {(title || actions) && (
        <div className="mb-4 flex items-start justify-between gap-3">
          <div className="flex items-start gap-3">
            {icon && <div className="mt-0.5 text-accent-blue">{icon}</div>}
            <div>
              {title && <h3 className="text-sm font-semibold tracking-wide text-slate-100">{title}</h3>}
              {subtitle && <p className="mt-0.5 text-xs text-slate-400">{subtitle}</p>}
            </div>
          </div>
          {actions}
        </div>
      )}
      {children}
    </div>
  );
}
