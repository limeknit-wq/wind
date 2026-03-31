export interface MenuItem {
  id: string;
  label: string;
  path?: string;
  children?: MenuItem[];
}

export interface TabItem {
  id: string;
  label: string;
  path: string;
  closable?: boolean;
}

export interface TableColumn {
  key: string;
  label: string;
  subLabel?: string;
  width?: number;
  align?: 'left' | 'center' | 'right';
  children?: TableColumn[];
}

export interface FilterField {
  type: 'select' | 'text' | 'date' | 'dateRange' | 'radio' | 'checkbox' | 'search';
  label: string;
  key: string;
  options?: { label: string; value: string }[];
  defaultValue?: string;
  placeholder?: string;
}
