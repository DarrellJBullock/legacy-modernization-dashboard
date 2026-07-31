import { AlertTriangle, Menu } from "lucide-react";
import { RoleSwitcher } from "./RoleSwitcher";

interface NavbarProps {
  title: string;
  onMenuClick: () => void;
  isFallback?: boolean;
}

export function Navbar({ title, onMenuClick, isFallback }: NavbarProps) {
  return (
    <header className="sticky top-0 z-20 flex items-center justify-between gap-3 border-b border-base-700/60 bg-base-900/80 px-4 py-3.5 backdrop-blur-md sm:px-6">
      <div className="flex items-center gap-3">
        <button onClick={onMenuClick} className="text-slate-400 hover:text-white lg:hidden" aria-label="Open navigation">
          <Menu size={20} />
        </button>
        <h1 className="text-base font-semibold text-white sm:text-lg">{title}</h1>
      </div>

      <div className="flex items-center gap-3">
        {isFallback && (
          <span className="hidden items-center gap-1.5 rounded-full border border-amber-500/40 bg-amber-500/10 px-3 py-1 text-xs font-medium text-amber-400 sm:inline-flex">
            <AlertTriangle size={13} />
            Fallback mode - local API unreachable
          </span>
        )}
        <RoleSwitcher />
      </div>
    </header>
  );
}
