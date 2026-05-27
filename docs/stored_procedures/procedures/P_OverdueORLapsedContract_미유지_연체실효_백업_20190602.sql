
 
   -- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.17
-- Description:	미유지(연체,실효)
-- 기준년월 을 추가함 (2016.11.11 IC,Kim
-- EXEC P_OverdueORLapsedContract_미유지_연체실효_백업_20190602 '0000000001','ISR112','연체','','','','201901','201901'
-- =============================================
CREATE PROCEDURE [dbo].[P_OverdueORLapsedContract_미유지_연체실효_백업_20190602](
	@점포코드		VARCHAR(10)	= ''
	, @보험사코드	VARCHAR(10)	= ''
	, @수납상태		VARCHAR(10)	= ''
	, @사원코드		VARCHAR(10)	= ''
	, @기준년월		VARCHAR(6)	= ''
	, @증권번호		VARCHAR(30)	= ''
	, @계약년월시작	VARCHAR(6)	= '201901'
	, @계약년월종료	VARCHAR(6)	= '201901'
	--, @종납월도시작	VARCHAR(6)	= '190001'
	--, @종납월도종료	VARCHAR(6)	= '999912'
)
AS
BEGIN
	SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @현재년월 VARCHAR(6) = ''

	SELECT @현재년월 = CONVERT(VARCHAR(6),GETDATE(),112);
	/*
		미유지 연체실효 

		- 계약상태 = 정상
		- 납입주기 <> '일시납'
		- 최종월도에 날짜가 제대로 있고
		- 계약일자도 제대로 있고
		- 소멸일자 와 납입만기일자가 지난건 제외
		- 최종납입월도가 기준년월 비교해서 = 2 이면,연체 2보다 크면, 실효로.
		계약마스터_연체V
	*/
	-- 20170330 s 어떤 이유인지 모르겠지만 갑자기 @종납월도 시작과 종료에 빈값이 들어옴
	--SELECT @종납월도시작	= CASE WHEN ISNULL(@종납월도시작, '') = '' THEN '190001' ELSE @종납월도시작 END
	--SELECT @종납월도종료	= CASE WHEN ISNULL(@종납월도종료, '') = '' THEN '999912' ELSE @종납월도종료 END

	--계약년월 대체
	SELECT @계약년월시작	= CASE WHEN ISNULL(@계약년월시작, '') = '' THEN @현재년월 ELSE @계약년월시작 END
	SELECT @계약년월종료	= CASE WHEN ISNULL(@계약년월종료, '') = '' THEN @현재년월 ELSE @계약년월종료 END

	SELECT @보험사코드		= ISNULL(@보험사코드, '')
	SELECT @사원코드		= ISNULL(@사원코드, '')
	SELECT @증권번호		= ISNULL(@증권번호, '')

	SELECT	A.보험사코드		AS 보험사코드
			,A.보험사명			AS 보험사명
			,A.증권번호			AS 증권번호
			,A.최종납입월도		AS 최종납입월도
			,A.계약상태_지사	AS 계약상태_지사
			,A.계약상태			AS 계약상태
			,A.계약일자			AS 계약일자
			,A.수납상태			AS 수납상태
			,A.수금사원코드		AS 수금사원코드
			,A.수금사원명		AS 수금사원명
			,A.수금_점포코드	AS 수금_점포코드
			,A.수금_직상점포	AS 수금_직상점포
			,A.상품명			AS 상품명
			,A.계약자명			AS 계약자명
			,A.원보험료			AS 원보험료
			,A.최종납입회차		AS 최종납입회차
			,A.납입기간			AS 납입기간
			,A.보험기간			AS 보험기간			
			,A.공유율
			,C.본부명_단축		AS 본부명
			,C.지사명			AS 지사명
			,C.지점명			AS 지점명
			,C.팀명				AS 팀명
			
			,D.위촉일자
			,(CASE WHEN D.위촉일자 <> '' THEN dbo.UFN_GET_위촉차월수(D.사원코드,@계약년월종료+'01') ELSE 0 END) AS 위촉차월수
	FROM	계약마스터_미유지V AS A
	       INNER JOIN	F_ORG_TopDown(@점포코드) AS C ON	A.수금_직상점포 = C.점포코드
		   INNER JOIN	사원마스터 AS D ON	A.수금사원코드 = D.사원코드
	WHERE	A.수납상태 = @수납상태
	AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원코드 END)
	=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	AND		(CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
	=		(CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호 END)
	
		 AND	(CASE @보험사코드	WHEN ''		THEN LEFT(A.보험사코드, 3)
								WHEN 'ISR1'	THEN LEFT(A.보험사코드, 4)
								WHEN 'ISR2' THEN LEFT(A.보험사코드, 4)
								ELSE
									보험사코드
								END)
	    =		(CASE @보험사코드	WHEN ''		THEN 'ISR'
								WHEN 'ISR1'	THEN LEFT(@보험사코드,4)
								WHEN 'ISR2'	THEN LEFT(@보험사코드,4)
								ELSE
									@보험사코드
								END)

	--계약년월대체 : 2019.06.03 백성흠(종납월도 대신)
	AND		A.계약일자 BETWEEN @계약년월시작+'01' AND @계약년월종료+'31'

	-- 20170322 s 종납월도 조건 추가
	--AND		최종납입월도 BETWEEN @종납월도시작 AND @종납월도종료
	ORDER BY A.수금_직상점포, A.보험사코드, A.수금사원코드, A.증권번호

	--SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
