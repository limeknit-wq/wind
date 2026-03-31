import React from 'react';

interface FilterRowProps {
  children: React.ReactNode;
}

export default function FilterRow({ children }: FilterRowProps) {
  return <div className="filter-row">{children}</div>;
}
