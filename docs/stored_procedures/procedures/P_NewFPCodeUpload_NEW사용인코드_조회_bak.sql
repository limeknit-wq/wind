

CREATE PROC [dbo].[P_NewFPCodeUpload_NEW사용인코드_조회]
/*========================================================*/
-- 작성일	:	2016.05.24
-- 작성자	:	S.H.J
-- 설명		:	신규 FP코드 등록 - 조회
-- 변경이력	:	 

-- exec [P_NewFPCodeUpload_NEW사용인코드_조회] ''
-- select * from 사원_사용인코드_신규업로드


/*========================================================*/
 @CD_COMPANY	AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법


	--FP코드 리스트
	SELECT	NJ.EMP_JUMIN
	,		NJ.SAWOONNAME		--사원명
	

	,		NJ.ISR101		--교보생명
	,		NJ.ISR101_DT	
	,		NJ.ISR102		--동부생명
	,		NJ.ISR102_DT
	,		NJ.ISR103		--동양생명
	,		NJ.ISR103_DT
	,		NJ.ISR104		--흥국생명
	,		NJ.ISR104_DT
	,		NJ.ISR105		--KDB생명
	,		NJ.ISR105_DT
	,		NJ.ISR106		--미래에셋
	,		NJ.ISR106_DT
	,		NJ.ISR107		--한화생명
	,		NJ.ISR107_DT
	,		NJ.ISR108		--삼성생명
	,		NJ.ISR108_DT
	,		NJ.ISR109		--AIA생명
	,		NJ.ISR109_DT
	,		NJ.ISR110		--알리안츠생명
	,		NJ.ISR110_DT
	,		NJ.ISR111		--신한생명
	,		NJ.ISR111_DT
	,		NJ.ISR112		--메트라이프생명
	,		NJ.ISR112_DT
	,		NJ.ISR113		--DGB생명
	,		NJ.ISR113_DT
	,		NJ.ISR114		--라이나생명
	,		NJ.ISR114_DT
	,		NJ.ISR115		--PCA생명
	,		NJ.ISR115_DT
	,		NJ.ISR116		--농협생명
	,		NJ.ISR116_DT
	,		NJ.ISR117		--현대라이프
	,		NJ.ISR117_DT
	,		NJ.ISR118		--ING생명
	,		NJ.ISR118_DT
	,		NJ.ISR119		--KB생명
	,		NJ.ISR119_DT

	--		2017.01.04 처브라이프 추가
	,		NJ.ISR120		--처브라이프
	,		NJ.ISR120_DT

	,		NJ.ISR201		--KB손보
	,		NJ.ISR201_DT
	,		NJ.ISR202		--동부화재
	,		NJ.ISR202_DT
	,		NJ.ISR203		--MG손보
	,		NJ.ISR203_DT
	,		NJ.ISR204		--AIG손보
	,		NJ.ISR204_DT
	,		NJ.ISR205		--메리츠화재
	,		NJ.ISR205_DT
	,		NJ.ISR206		--한화손보
	,		NJ.ISR206_DT
	,		NJ.ISR207		--현대해상
	,		NJ.ISR207_DT
	,		NJ.ISR208		--흥국화재
	,		NJ.ISR208_DT
	,		NJ.ISR209		--롯데손보
	,		NJ.ISR209_DT
	,		NJ.ISR210		--삼성화재
	,		NJ.ISR210_DT
	,		NJ.ISR211		--제일화재
	,		NJ.ISR211_DT
	,		NJ.ISR212		--농협손보
	,		NJ.ISR212_DT

	,		NJ.CD_COMPANY
	,		NJ.DELEGATEMPNO		--모집인사번

	FROM	사원_사용인코드_신규업로드		NJ
			INNER JOIN F_ORG_TopDown_현시점(@CD_COMPANY) CD ON NJ.CD_COMPANY = CD.점포코드

	--WHERE	 NJ.CD_COMPANY LIKE @CD_COMPANY + '%'
	
	ORDER BY  NJ.DELEGATEMPNO
	;

END

