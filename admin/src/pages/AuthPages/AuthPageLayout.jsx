import React from "react";
import GridShape from "../../components/common/GridShape";
import { Link } from "react-router";
import ThemeTogglerTwo from "../../components/common/ThemeTogglerTwo";

export default function AuthLayout({ children }) {
  return (
    <div className="relative p-6 bg-white z-1 dark:bg-gray-900 sm:p-0">
      <div className="relative flex flex-col justify-center w-full h-screen lg:flex-row dark:bg-gray-900 sm:p-0">
        {children}
        <div className="items-center hidden w-full h-full lg:w-1/2 bg-gradient-to-br from-brand-950 via-brand-900 to-emerald-950 dark:from-gray-900 dark:to-brand-950 lg:grid">
          <div className="relative flex items-center justify-center z-1">
            {/* <!-- ===== Common Grid Shape Start ===== --> */}
            <GridShape />
            <div className="flex flex-col items-center max-w-sm px-6 text-center">
              <Link to="/admin" className="block mb-5 transition-transform duration-200 hover:scale-[1.02]">
                <img
                  width={250}
                  height={50}
                  src="/images/logo/auth-logo.png"
                  alt="Logo"
                />
              </Link>
              <p className="text-base font-medium text-gray-200 dark:text-white/80 leading-relaxed">
                Biến việc nấu nướng trở nên dễ dàng và thú vị hơn
              </p>
            </div>
          </div>
        </div>
        <div className="fixed z-50 hidden bottom-6 right-6 sm:block">
          <ThemeTogglerTwo />
        </div>
      </div>
    </div>
  );
}
