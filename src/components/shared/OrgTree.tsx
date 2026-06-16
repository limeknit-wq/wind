import { useState, useCallback, useMemo } from 'react';
import { MEGALIFE_ONLY, pickMegalifeSubtree, type OrgTreeNode } from '../../store/orgStore';

/** 조직트리에 사원 목록을 표시하기 위한 타입 */
export interface OrgTreeEmployee {
  employeeCode: string;
  employeeName: string;
  rankCode?: string;
  rankName?: string;
  resignedYn?: string;
}

interface OrgTreeProps {
  nodes: OrgTreeNode[];
  selectedCode?: string;
  onSelect?: (node: OrgTreeNode) => void;
  /** 점포코드 → 사원 목록 맵 (각 노드가 독립적으로 사원 표시) */
  employeeMap?: Record<string, OrgTreeEmployee[]>;
  selectedEmployeeCode?: string;
  onEmployeeClick?: (emp: OrgTreeEmployee) => void;
}

function TreeNode({
  node,
  depth,
  selectedCode,
  expandedSet,
  onToggle,
  onSelect,
  employeeMap,
  selectedEmployeeCode,
  onEmployeeClick,
}: {
  node: OrgTreeNode;
  depth: number;
  selectedCode?: string;
  expandedSet: Set<string>;
  onToggle: (code: string) => void;
  onSelect?: (node: OrgTreeNode) => void;
  employeeMap?: Record<string, OrgTreeEmployee[]>;
  selectedEmployeeCode?: string;
  onEmployeeClick?: (emp: OrgTreeEmployee) => void;
}) {
  const isExpanded = expandedSet.has(node.storeCode);
  const isSelected = node.storeCode === selectedCode;
  const nodeEmployees = employeeMap?.[node.storeCode];
  const hasChildren = node.children.length > 0;
  const hasEmployees = nodeEmployees && nodeEmployees.length > 0;
  const hasToggle = hasChildren || hasEmployees;

  return (
    <>
      <div
        className={`org-tree-node${isSelected ? ' selected' : ''}`}
        style={{ paddingLeft: 6 + depth * 16 }}
        onClick={() => {
          onSelect?.(node);
          if (hasToggle) onToggle(node.storeCode);
        }}
      >
        {hasToggle ? (
          <span className="org-tree-toggle">{isExpanded ? '▼' : '▶'}</span>
        ) : (
          <span className="org-tree-toggle" style={{ visibility: 'hidden' }}>▶</span>
        )}
        <span className="org-tree-icon">📁</span>
        <span className="org-tree-label">{node.storeName}</span>
      </div>
      {isExpanded && hasEmployees &&
        nodeEmployees.map((emp) => (
          <div
            key={emp.employeeCode}
            className={`org-tree-node${emp.employeeCode === selectedEmployeeCode ? ' emp-selected' : ''}`}
            style={{ paddingLeft: 6 + (depth + 1) * 16, cursor: 'pointer' }}
            onClick={(e) => {
              e.stopPropagation();
              onEmployeeClick?.(emp);
            }}
          >
            <span className="org-tree-toggle" style={{ visibility: 'hidden' }}>▶</span>
            <span className="org-tree-icon" style={{ fontSize: 11 }}>👤</span>
            <span className="org-tree-label">
              {emp.employeeName}
              <span style={{ opacity: 0.6, marginLeft: 4, fontSize: 10 }}>
                [{emp.rankName ?? emp.rankCode ?? ''}]
              </span>
            </span>
          </div>
        ))}
      {isExpanded &&
        node.children.map((child) => (
          <TreeNode
            key={child.storeCode}
            node={child}
            depth={depth + 1}
            selectedCode={selectedCode}
            expandedSet={expandedSet}
            onToggle={onToggle}
            onSelect={onSelect}
            employeeMap={employeeMap}
            selectedEmployeeCode={selectedEmployeeCode}
            onEmployeeClick={onEmployeeClick}
          />
        ))}
    </>
  );
}


export default function OrgTree({
  nodes,
  selectedCode,
  onSelect,
  employeeMap,
  selectedEmployeeCode,
  onEmployeeClick,
}: OrgTreeProps) {
  // 메가라이프 전용 모드: 전 회사 트리를 메가라이프 서브트리로 한정.
  // (메가라이프 노드를 못 찾으면 누수 방지를 위해 원본 유지 — 이미 다른 조직으로 한정된 트리 등)
  const displayNodes = useMemo(() => {
    if (!MEGALIFE_ONLY) return nodes;
    const sub = pickMegalifeSubtree(nodes);
    return sub.length ? sub : nodes;
  }, [nodes]);

  const [expandedSet, setExpandedSet] = useState<Set<string>>(() => {
    return new Set(displayNodes.map((n) => n.storeCode));
  });
  const handleToggle = useCallback((code: string) => {
    setExpandedSet((prev) => {
      const next = new Set(prev);
      if (next.has(code)) next.delete(code);
      else next.add(code);
      return next;
    });
  }, []);

  return (
    <div className="org-tree-panel">
      <div className="org-tree-header">
        <label className="filter-radio">
          <input type="radio" name="orgTreeMode" value="store" defaultChecked />
          조직
        </label>
      </div>
      <div className="org-tree-title">조직명</div>
      <div className="org-tree">
        {displayNodes.length === 0 ? (
          <div className="no-data" style={{ padding: '40px 0' }}>데이터 없음</div>
        ) : (
          displayNodes.map((node) => (
            <TreeNode
              key={node.storeCode}
              node={node}
              depth={0}
              selectedCode={selectedCode}
              expandedSet={expandedSet}
              onToggle={handleToggle}
              onSelect={onSelect}
              employeeMap={employeeMap}
              selectedEmployeeCode={selectedEmployeeCode}
              onEmployeeClick={onEmployeeClick}
            />
          ))
        )}
      </div>
    </div>
  );
}
