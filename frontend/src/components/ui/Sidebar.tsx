import { clsx } from "clsx";
import { Boxes, X } from "lucide-react";
import { NavLink } from "react-router-dom";
import { useRole } from "../../hooks/useRole";
import { ABOUT_ITEM, NAV_ITEMS } from "./navConfig";

interface SidebarProps {
  open: boolean;
  onClose: () => void;
}

export function Sidebar({ open, onClose }: SidebarProps) {
  const { canAccess } = useRole();
  const visibleItems = NAV_ITEMS.filter((item) => canAccess(item.module));

  return (
    <>
      {open && <div className="fixed inset-0 z-30 bg-black/60 lg:hidden" onClick={onClose} />}

      <aside
        className={clsx(
          "fixed inset-y-0 left-0 z-40 flex w-64 flex-col border-r border-base-700/60 bg-base-900/95 backdrop-blur-sm transition-transform lg:static lg:translate-x-0",
          open ? "translate-x-0" : "-translate-x-full"
        )}
      >
        <div className="flex items-center justify-between px-5 py-5">
          <div className="flex items-center gap-2.5">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-gradient-to-br from-accent-blue to-accent-purple text-white">
              <Boxes size={18} />
            </div>
            <div>
              <p className="text-sm font-bold leading-tight text-white">AcmeOps</p>
              <p className="text-[11px] leading-tight text-slate-500">Modernization Center</p>
            </div>
          </div>
          <button onClick={onClose} className="text-slate-400 hover:text-white lg:hidden" aria-label="Close navigation">
            <X size={18} />
          </button>
        </div>

        <nav className="scrollbar-thin flex-1 space-y-1 overflow-y-auto px-3 py-2">
          {visibleItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.to === "/"}
              onClick={onClose}
              className={({ isActive }) =>
                clsx(
                  "flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium transition-colors",
                  isActive ? "bg-accent-blue/15 text-accent-blue" : "text-slate-400 hover:bg-base-800 hover:text-slate-100"
                )
              }
            >
              <item.icon size={17} strokeWidth={2} />
              {item.label}
            </NavLink>
          ))}
        </nav>

        <div className="border-t border-base-700/60 px-3 py-3">
          <NavLink
            to={ABOUT_ITEM.to}
            onClick={onClose}
            className={({ isActive }) =>
              clsx(
                "flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium transition-colors",
                isActive ? "bg-accent-blue/15 text-accent-blue" : "text-slate-400 hover:bg-base-800 hover:text-slate-100"
              )
            }
          >
            <ABOUT_ITEM.icon size={17} strokeWidth={2} />
            {ABOUT_ITEM.label}
          </NavLink>
        </div>
      </aside>
    </>
  );
}
