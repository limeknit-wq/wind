interface BreadcrumbProps {
  paths: string[];
}

export default function Breadcrumb({ paths }: BreadcrumbProps) {
  return (
    <div className="breadcrumb">
      {paths.map((segment, index) => {
        const isLast = index === paths.length - 1;
        return (
          <span key={index}>
            {index > 0 && <span> &gt; </span>}
            <span className={isLast ? 'bc-current' : ''}>{segment}</span>
          </span>
        );
      })}

      <div className="breadcrumb-actions">
        <button className="breadcrumb-btn">★ 즐겨찾기</button>
        <button className="breadcrumb-btn"># [필독]사용방법</button>
      </div>
    </div>
  );
}
