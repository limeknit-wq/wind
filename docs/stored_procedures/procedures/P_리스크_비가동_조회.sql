
-- =============================================
-- Author:		박지영
-- Create date: 2020 01 29
-- Description:	집중관리 비가동자 조회

-- select * from 리스크_비가동V  WHERE 기준년월  ='202001' 
-- EXEC dbo.P_리스크_비가동_조회 '0000000000' ,'202001' , '' ,'','','2',''
-- =============================================


-- 생성
CREATE PROCEDURE [dbo].[P_리스크_비가동_조회]
(
	 @점포코드			VARCHAR(10)	= ''
	,@기준년월			VARCHAR(8)	= ''
	,@진행상태			VARCHAR(10)	= ''
	,@관련사원코드		VARCHAR(10)	= ''
	,@사유등록			VARCHAR(100)= ''
	,@인사유의자여부	VARCHAR(10)	= ''
	,@비가동_6개월의견	VARCHAR(100)= ''
	,@비가동_3개월결정	VARCHAR(2)= ''
	,@비가동_6개월결정	VARCHAR(2)= ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	IF ISNULL(@진행상태,'') = '99'
	BEGIN
		SELECT
			 A.기준년월
			,A.진행상태
			,A.인사유의자여부
			 
			,A.비가동_3개월   
			,A.비가동_3개월사유
			,A.비가동_3개월결정
			,A.비가동_6개월   
			,A.비가동_6개월의견
			,A.비가동_6개월결정
			 
			,A.사업단 AS 사업단코드
			,A.사업단명 AS 사업단명
			,A.지점 AS 지점코드
			,A.지점명
			,A.관련사원코드 AS 사원코드
			,A.사원명
			,A.입사일자
			,A.퇴직일자 AS 퇴사일자
			 
			,A.가동건수_당월
			,A.가동건수_M1
			,A.가동건수_M2
			,A.가동건수_M3
			,A.가동건수_M4
			,A.가동건수_M5
			,A.가동건수_M6
			,A.재직구분명

			,0 AS CHK
		FROM	리스크_비가동V  AS A (NOLOCK)
		INNER JOIN 
				F_ORG_TOPDOWN(@점포코드) OG 
		ON		A.직상점포코드 = OG.점포코드	
		WHERE	A.기준년월 = @기준년월
		AND ISNULL(A.진행상태,'') <> '04' -- 04: 본사
		AND		A.관련사원코드 LIKE @관련사원코드 +'%'
		AND		A.관련사원코드 <> '99990'				-- 장미순 대리님 요청으로 사원코드 99990 제외
		AND	(
				(@인사유의자여부 = '1' AND 인사유의자여부 = 'Y')
				OR
				(@인사유의자여부 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
				OR
				(ISNULL(@인사유의자여부,'') = '' AND 1=1)
			)
		AND	(
				(@사유등록 = '1' AND ISNULL(A.비가동_3개월사유,'') <> '')
				OR
				(@사유등록 = '2' AND ISNULL(A.비가동_3개월사유, '') = '')
				OR
				(ISNULL(@사유등록,'') = '' AND 1=1)
			)
		AND	(
				(@비가동_6개월의견 = '1' AND ISNULL(A.비가동_6개월의견,'') <> '')
				OR
				(@비가동_6개월의견 = '2' AND ISNULL(A.비가동_6개월의견, '') = '')
				OR
				(ISNULL(@비가동_6개월의견,'') = '' AND 1=1)
			)
		AND isnull(A.비가동_3개월결정,'') LIKE @비가동_3개월결정 + '%'
		AND isnull(A.비가동_6개월결정,'') LIKE @비가동_6개월결정 + '%'

		order by OG.순서3,A.관련사원코드
	END -- END OF IF @진행상태 <> 본사

	ELSE
	BEGIN
		SELECT
			 A.기준년월
			,A.진행상태
			,A.인사유의자여부
			 
			,A.비가동_3개월   
			,A.비가동_3개월사유
			,A.비가동_3개월결정
			,A.비가동_6개월   
			,A.비가동_6개월의견
			,A.비가동_6개월결정
			 
			,A.사업단 AS 사업단코드
			,A.사업단명 AS 사업단명
			,A.지점 AS 지점코드
			,A.지점명
			,A.관련사원코드 AS 사원코드
			,A.사원명
			,A.입사일자
			,A.퇴직일자 AS 퇴사일자
			 
			,A.가동건수_당월
			,A.가동건수_M1
			,A.가동건수_M2
			,A.가동건수_M3
			,A.가동건수_M4
			,A.가동건수_M5
			,A.가동건수_M6
			,A.재직구분명

			,0 AS CHK
		FROM	리스크_비가동V  AS A (NOLOCK)
		INNER JOIN 
				F_ORG_TOPDOWN(@점포코드) OG 
		ON		A.직상점포코드 = OG.점포코드
		
		WHERE	A.기준년월 = @기준년월
		AND		A.관련사원코드 LIKE @관련사원코드 +'%'
		AND		A.관련사원코드 <> '99990'
		AND	(
				(@인사유의자여부 = '1' AND 인사유의자여부 = 'Y')
				OR
				(@인사유의자여부 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
				OR
				(ISNULL(@인사유의자여부,'') = '' AND 1=1)
			)
		AND	(
				(@사유등록 = '1' AND ISNULL(A.비가동_3개월사유,'') <> '')
				OR
				(@사유등록 = '2' AND ISNULL(A.비가동_3개월사유, '') = '')
				OR
				(ISNULL(@사유등록,'') = '' AND 1=1)
			)
		AND	(
				(@비가동_6개월의견 = '1' AND ISNULL(A.비가동_6개월의견,'') <> '')
				OR
				(@비가동_6개월의견 = '2' AND ISNULL(A.비가동_6개월의견, '') = '')
				OR
				(ISNULL(@비가동_6개월의견,'') = '' AND 1=1)
			)
	--	AND (
	--			(ISNULL(@진행상태,'') = '' AND ISNULL(A.진행상태,'') <> '04' )--본사승인
	--			OR
	--			(ISNULL(@진행상태,'') <> '' AND ISNULL(A.진행상태,'') LIKE ISNULL(@진행상태,'') + '%')
	--		)
		AND A.진행상태 LIKE ISNULL(@진행상태,'') + '%'
		AND isnull(A.비가동_3개월결정,'') LIKE @비가동_3개월결정 + '%'
		AND isnull(A.비가동_6개월결정,'') LIKE @비가동_6개월결정 + '%'
		order by OG.순서3,A.관련사원코드
	END -- END OF ELSE


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END