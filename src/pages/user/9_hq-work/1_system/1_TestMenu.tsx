import FormTable from '../../../../components/shared/FormTable';
import FontSizeControl from '../../../../components/shared/FontSizeControl';
import { useFontScale } from '../../../../hooks/useFontScale';

export default function TestMenu() {
  const headerFont = useFontScale('fontScale:headerNav', 1);
  const sidebarFont = useFontScale('fontScale:sidebar', 1);
  const globalFont = useFontScale('fontScale:global', 1);

  return (
    <div className="page-content">
      <FormTable
        title="화면설정"
        fields={[
          [
            {
              label: '상단메뉴 글자크기',
              value: (
                <FontSizeControl
                  scale={headerFont.scale}
                  onIncrease={headerFont.increase}
                  onDecrease={headerFont.decrease}
                  onReset={headerFont.reset}
                  title="상단 메뉴 글자 크기"
                />
              ),
            },
          ],
          [
            {
              label: '왼쪽메뉴 글자크기',
              value: (
                <FontSizeControl
                  scale={sidebarFont.scale}
                  onIncrease={sidebarFont.increase}
                  onDecrease={sidebarFont.decrease}
                  onReset={sidebarFont.reset}
                  title="왼쪽 메뉴 글자 크기"
                />
              ),
            },
          ],
          [
            {
              label: '본문 글자크기',
              value: (
                <FontSizeControl
                  scale={globalFont.scale}
                  onIncrease={globalFont.increase}
                  onDecrease={globalFont.decrease}
                  onReset={globalFont.reset}
                  title="본문 글자 크기"
                />
              ),
            },
          ],
        ]}
      />
    </div>
  );
}
