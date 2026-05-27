
CREATE PROCEDURE [dbo].[P_OrgCmpPgm_지사코드_본사_삭제]
/*========================================================*/
-- 작성일	:	2023.09.05
-- 작성자	:	이소연
-- 설명		:	조직 등록 관리 - 지사코드(본사) 리스트 삭제
-- 변경이력	:	
-- select * from 점포_원수사등록지사코드_본사관리 order by 수정일자 desc
 
　
/*========================================================*/
@점포코드				AS	NVARCHAR(256)	=	''　
,@보험사코드			AS	NVARCHAR(256)		=	''
,@등록지사코드			AS	NVARCHAR(20)	=	''
AS 

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on


DELETE FROM 점포_원수사등록지사코드_본사관리
WHERE 점포코드 = @점포코드
	AND 보험사코드 = @보험사코드
	AND 등록지사코드 = @등록지사코드

END


