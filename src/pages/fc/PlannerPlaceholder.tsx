interface Props {
  title: string;
}

export default function PlannerPlaceholder({ title }: Props) {
  return (
    <div className="planner-placeholder">
      <span className="material-symbols-rounded planner-placeholder-icon">construction</span>
      <h2>{title}</h2>
      <p>페이지 준비 중입니다</p>
    </div>
  );
}
