import { useState } from 'react';

/**
 * 단순 id/name 기반 트리 컴포넌트.
 *
 * - `id`/`name`/`children?` 구조의 임의 트리에 사용.
 * - 클릭 시 펼침/접힘 + 선택 콜백 호출.
 * - 점포 데이터 전용 트리는 별도의 `OrgTree.tsx`를 사용할 것.
 */

export interface TreeNode {
  id: string;
  name: string;
  children?: TreeNode[];
}

interface TreeProps {
  nodes: TreeNode[];
  selectedId?: string;
  onSelect?: (id: string) => void;
}

function TreeItem({
  node,
  level,
  selectedId,
  onSelect,
}: {
  node: TreeNode;
  level: number;
  selectedId?: string;
  onSelect?: (id: string) => void;
}) {
  const [expanded, setExpanded] = useState(level === 0);
  const hasChildren = !!node.children && node.children.length > 0;
  const isSelected = selectedId === node.id;

  return (
    <div>
      <div
        className={`tree-node${isSelected ? ' selected' : ''}`}
        style={{ paddingLeft: level * 16 + 8 }}
        onClick={() => {
          onSelect?.(node.id);
          if (hasChildren) setExpanded(!expanded);
        }}
      >
        {hasChildren && <span className="tree-toggle">{expanded ? '▼' : '▶'}</span>}
        {node.name}
      </div>
      {expanded &&
        node.children?.map((child) => (
          <TreeItem
            key={child.id}
            node={child}
            level={level + 1}
            selectedId={selectedId}
            onSelect={onSelect}
          />
        ))}
    </div>
  );
}

export default function Tree({ nodes, selectedId, onSelect }: TreeProps) {
  return (
    <>
      {nodes.map((node) => (
        <TreeItem
          key={node.id}
          node={node}
          level={0}
          selectedId={selectedId}
          onSelect={onSelect}
        />
      ))}
    </>
  );
}
