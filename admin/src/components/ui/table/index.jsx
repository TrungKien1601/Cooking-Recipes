// Table Component
const Table = ({ children, className = "" }) => {
  return <table className={`min-w-full border-collapse ${className}`}>{children}</table>;
};

// TableHeader Component
const TableHeader = ({ children, className = "" }) => {
  return (
    <thead className={`bg-gray-50/90 dark:bg-white/[0.03] ${className}`}>
      {children}
    </thead>
  );
};

// TableBody Component
const TableBody = ({ children, className = "" }) => {
  return <tbody className={className}>{children}</tbody>;
};

// TableRow Component
const TableRow = ({ children, className = "", onClick }) => {
  return (
    <tr
      className={`transition-colors duration-150 ${onClick ? "cursor-pointer" : ""} ${className}`}
      onClick={onClick}
    >
      {children}
    </tr>
  );
};

// TableCell Component
const TableCell = ({ children, isHeader = false, className = "", ...props }) => {
  const CellTag = isHeader ? "th" : "td";
  const headerTone = isHeader ? "uppercase tracking-wide font-semibold text-gray-600 dark:text-gray-300" : "";
  return (
    <CellTag className={`${headerTone} ${className}`} {...props}>
      {children}
    </CellTag>
  );
};

export { Table, TableHeader, TableBody, TableRow, TableCell };
