-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.08
-- Description:	전화설치 사용현황 전체생성, 개별생성
-- SELECT * FROM 점포_통신기기
-- =============================================
CREATE PROCEDURE [dbo].[P_NetworkInstallationUseList_전화설치사용_생성]
 @점포코드			AS	NVARCHAR(10)

,@등록사원코드		AS	NVARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;

	
	--임시테이블 생성
	IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table' AND type = 'U')
	CREATE TABLE #temp_table (
	 점포코드					NVARCHAR(10)
	,보험사지원여부				NVARCHAR(1)
	,명의						NVARCHAR(10)
	,인터넷계약통신사			NVARCHAR(10)
	,인터넷약정기간				NVARCHAR(10)
	,인터넷잔여기간				NVARCHAR(10)
	,인터넷월약정금액			NUMERIC(18, 0)
	,유선총회선수				SMALLINT
	,유선전화번호				NVARCHAR(15)
	,유선팩스번호				NVARCHAR(15)
	,유선계약통신사				NVARCHAR(10)
	,유선월평균사용료			NUMERIC(18, 0)
	,인터넷총회선수				SMALLINT
	,인터넷전화번호				NVARCHAR(15)
	,인터넷팩스번호				NVARCHAR(15)
	,인터넷전화계약통신사		NVARCHAR(10)
	,인터넷전화월평균사용료		NUMERIC(18, 0)
	,비고						NVARCHAR(50)
	)
	--수수료지급구분 임시 저장
	INSERT INTO #temp_table
	SELECT	GT.점포코드
	,		GT.보험사지원여부			
	,		GT.명의					
	,		GT.인터넷계약통신사		
	,		GT.인터넷약정기간			
	,		GT.인터넷잔여기간			
	,		GT.인터넷월약정금액		
	,		GT.유선총회선수			
	,		GT.유선전화번호			
	,		GT.유선팩스번호			
	,		GT.유선계약통신사			
	,		GT.유선월평균사용료		
	,		GT.인터넷총회선수			
	,		GT.인터넷전화번호			
	,		GT.인터넷팩스번호			
	,		GT.인터넷전화계약통신사	
	,		GT.인터넷전화월평균사용료	
	,		GT.비고					
	
	FROM	점포_통신기기	GT
			INNER JOIN	F_ORG_TopDown(@점포코드) CD ON GT.점포코드 = CD.점포코드
	;

	--기등록건 삭제
	DELETE	GT
	FROM	점포_통신기기	GT
			INNER JOIN	F_ORG_TopDown(@점포코드) CD ON GT.점포코드 = CD.점포코드
	;
			
	INSERT INTO	점포_통신기기
	(	점포코드
	
	,	등록사원코드
	,	등록일자
	,	수정사원코드
	,	수정일자
	)
	--협회 등록된 지점만
	SELECT	CM.점포코드
	
	,		''
	,		GETDATE()
	,		''
	,		GETDATE()

	FROM	점포마스터								CM
			INNER JOIN	F_ORG_TopDown(@점포코드)	CD	ON CM.점포코드 = CD.점포코드

	WHERE	CM.사용여부 = 'T'		--AC.YN_USE = 'T'
	AND		CM.점포영업유무 = 'T'  --AC.YN_LEASEDISPLAY = 'T'
	AND		CM.과거점포코드 NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE') --CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
	AND		ISDATE(CM.협회신고일) = 1
	AND		ISNULL(CM.협회폐쇄일, '') = ''
	
	--수수료지급구분 업데이트
	UPDATE	점포_통신기기
	SET		보험사지원여부				= B.보험사지원여부			
	,		명의						= B.명의					
	,		인터넷계약통신사			= B.인터넷계약통신사		
	,		인터넷약정기간				= B.인터넷약정기간			
	,		인터넷잔여기간				= B.인터넷잔여기간			
	,		인터넷월약정금액			= B.인터넷월약정금액		
	,		유선총회선수				= B.유선총회선수			
	,		유선전화번호				= B.유선전화번호			
	,		유선팩스번호				= B.유선팩스번호			
	,		유선계약통신사				= B.유선계약통신사			
	,		유선월평균사용료			= B.유선월평균사용료		
	,		인터넷총회선수				= B.인터넷총회선수			
	,		인터넷전화번호				= B.인터넷전화번호			
	,		인터넷팩스번호				= B.인터넷팩스번호			
	,		인터넷전화계약통신사		= B.인터넷전화계약통신사	
	,		인터넷전화월평균사용료		= B.인터넷전화월평균사용료	
	,		비고						= B.비고					
	
	FROM	점포_통신기기	A
			INNER JOIN #temp_table		B	ON	A.점포코드 = B.점포코드
	;
	


   
END

