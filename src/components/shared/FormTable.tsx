import React from 'react';

interface FormField {
  label: string;
  value?: React.ReactNode;
  span?: number;
  required?: boolean;
}

interface FormTableProps {
  fields: FormField[][];
  title?: string;
}

export default function FormTable({ fields, title }: FormTableProps) {
  return (
    <div>
      {title && <div className="section-title">{title}</div>}
      <div className="form-area">
        {fields.map((row, rowIndex) => (
          <div className="form-row" key={rowIndex}>
            {row.map((field, fieldIndex) => (
              <React.Fragment key={fieldIndex}>
                <div
                  className={`form-cell-label${field.required ? ' required' : ''}`}
                >
                  {field.label}
                </div>
                <div
                  className="form-cell-value"
                  style={field.span && field.span > 1 ? { flex: field.span } : undefined}
                >
                  {field.value}
                </div>
              </React.Fragment>
            ))}
          </div>
        ))}
      </div>
    </div>
  );
}
