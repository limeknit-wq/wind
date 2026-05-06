import { useState, useCallback } from 'react';
import type { OrgTreeNode } from '../../store/orgStore';

/** 조직트리에 사원 목록을 표시하기 위한 타입 */
export interface OrgTreeEmployee {
  employeeCode: string;
  employeeName: string;
  rankCode?: string;
  resignedYn?: string;
}

interface OrgTreeProps {
  nodes: OrgTreeNode[];
  selectedCode?: string;
  onSelect?: (node: OrgTreeNode) => void;
  /** 선택된 조직 소속 사원 목록 (해당 조직 노드 아래에 표시) */
  employees?: OrgTreeEmployee[];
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
  employees,
  selectedEmployeeCode,
  onEmployeeClick,
}: {
  node: OrgTreeNode;
  depth: number;
  selectedCode?: string;
  expandedSet: Set<string>;
  onToggle: (code: string) => void;
  onSelect?: (node: OrgTreeNode) => void;
  employees?: OrgTreeEmployee[];
  selectedEmployeeCode?: string;
  onEmployeeClick?: (emp: OrgTreeEmployee) => void;
}) {
  const hasChildren = node.children.length > 0;
  const isExpanded = expandedSet.has(node.storeCode);
  const isSelected = node.storeCode === selectedCode;
  const showEmployees = isSelected && employees && employees.length > 0;

  return (
    <>
      <div
        className={`org-tree-node${isSelected ? ' selected' : ''}`}
        style={{ paddingLeft: 6 + depth * 16 }}
        onClick={() => {
          onSelect?.(node);
          if (hasChildren) onToggle(node.storeCode);
        }}
      >
        {hasChildren ? (
          <span className="org-tree-toggle">{isExpanded ? '▼' : '▶'}</span>
        ) : (
          <span className="org-tree-toggle" style={{ visibility: 'hidden' }}>▶</span>
        )}
        <span className="org-tree-icon">{hasChildren ? '📂' : '📁'}</span>
        <span className="org-tree-label">{node.storeName}</span>
      </div>
      {/* 선택된 조직 노드 바로 아래에 사원 목록 표시 */}
      {showEmployees &&
        employees.map((emp) => (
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
                [{emp.rankCode ?? ''}]
              </span>
              {emp.resignedYn === 'Y' && (
                <span style={{ color: '#f66', marginLeft: 4, fontSize: 10 }}>퇴</span>
              )}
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
            employees={employees}
            selectedEmployeeCode={selectedEmployeeCode}
            onEmployeeClick={onEmployeeClick}
          />
        ))}
    </>
  );
}

function collectAllCodes(nodes: OrgTreeNode[]): string[] {
  const codes: string[] = [];
  const walk = (list: OrgTreeNode[]) => {
    for (const n of list) {
      if (n.children.length > 0) {
        codes.push(n.storeCode);
        walk(n.children);
      }
    }
  };
  walk(nodes);
  return codes;
}

export default function OrgTree({
  nodes,
  selectedCode,
  onSelect,
  employees,
  selectedEmployeeCode,
  onEmployeeClick,
}: OrgTreeProps) {
  const [expandedSet, setExpandedSet] = useState<Set<string>>(() => {
    return new Set(nodes.map((n) => n.storeCode));
  });
  const [expandMode, setExpandMode] = useState<'collapse' | 'expand'>('collapse');

  const handleToggle = useCallback((code: string) => {
    setExpandedSet((prev) => {
      const next = new Set(prev);
      if (next.has(code)) next.delete(code);
      else next.add(code);
      return next;
    });
  }, []);

  const handleExpandAll = () => {
    setExpandedSet(new Set(collectAllCodes(nodes)));
    setExpandMode('expand');
  };

  const handleCollapseAll = () => {
    setExpandedSet(new Set());
    setExpandMode('collapse');
  };

  return (
    <div className="org-tree-panel">
      <div className="org-tree-header">
        <label className="filter-radio">
          <input type="radio" name="orgTreeMode" value="store" defaultChecked />
          점포
        </label>
        <label className="filter-radio">
          <input
            type="radio"
            name="orgTreeExpand"
            value="collapse"
            checked={expandMode === 'collapse'}
            onChange={() => handleCollapseAll()}
          />
          접기
        </label>
        <label className="filter-radio">
          <input
            type="radio"
            name="orgTreeExpand"
            value="expand"
            checked={expandMode === 'expand'}
            onChange={() => handleExpandAll()}
          />
          열기
        </label>
      </div>
      <div className="org-tree-title">조직명</div>
      <div className="org-tree">
        {nodes.length === 0 ? (
          <div className="no-data" style={{ padding: '40px 0' }}>데이터 없음</div>
        ) : (
          nodes.map((node) => (
            <TreeNode
              key={node.storeCode}
              node={node}
              depth={0}
              selectedCode={selectedCode}
              expandedSet={expandedSet}
              onToggle={handleToggle}
              onSelect={onSelect}
              employees={employees}
              selectedEmployeeCode={selectedEmployeeCode}
              onEmployeeClick={onEmployeeClick}
            />
          ))
        )}
      </div>
    </div>
  );
}
