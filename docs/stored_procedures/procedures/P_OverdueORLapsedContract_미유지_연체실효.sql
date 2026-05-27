
 
/********************************************************************
-- Author:		S.H.J
-- Create date: 2016.10.17
-- Description:	미유지(연체,실효)
-- 기준년월 을 추가함 (2016.11.11 IC,Kim)
-- 변경이력
    -.검색조건 
	    1.수납상태 = 연체 : 계약상태 = 정상, 수납상태 = 연체/실효 (수납상태 -> 연체 표현)
		2.수납상태 = 실효 : 계약상태 = 실효, 수납상태 = 연체/실효 (수납상태 -> 연체 표현)

-- EXEC P_OverdueORLapsedContract_미유지_연체실효 '0000000001','ISR112','연체','','202003','202006','202003','202006'
*********************************************************************/

 -- drop proc P_OverdueORLapsedContract_미유지_연체실효

CREATE PROCEDURE [dbo].[P_OverdueORLapsedContract_미유지_연체실효](
	@점포코드		    VARCHAR(10)	= ''
	,@보험사코드	    VARCHAR(10)	= ''
	,@수납상태		    VARCHAR(20)	= ''  --연체/실효
	,@사원코드		    VARCHAR(10)	= ''  --수금사원코드
	,@기준년월		    VARCHAR(6)	= ''
	,@증권번호		    VARCHAR(30)	= ''
	,@계약년월시작	    VARCHAR(6)	= '201901'
	,@계약년월종료	    VARCHAR(6)	= '201901'
	,@최종납입월도시작	VARCHAR(6)	= '201901'
	,@최종납입월도종료	VARCHAR(6)	= '201901'
	,@계약자명		    VARCHAR(20)	= ''
	,@피보험자명	    VARCHAR(20)	= ''
	,@상품종류			varchar(10) = '' -- 2020.05.12 손혜진 추가
	,@시작회차			int = 0  -- 2020.05.12 손혜진 추가
	,@종료회차			int = 0  -- 2020.05.12 손혜진 추가
)
AS
BEGIN
	SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @현재년월  VARCHAR(6) = ''
	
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

	--계약년월 대체
	SELECT @계약년월시작	= CASE WHEN ISNULL(@계약년월시작, '') = '' THEN @현재년월 ELSE @계약년월시작 END
	SELECT @계약년월종료	= CASE WHEN ISNULL(@계약년월종료, '') = '' THEN @현재년월 ELSE @계약년월종료 END

	SELECT @보험사코드		= ISNULL(@보험사코드, '')

	IF @보험사코드 = 'ISR100' SET @보험사코드 = 'ISR1'
	IF @보험사코드 = 'ISR200' SET @보험사코드 = 'ISR2'
	IF @보험사코드 = 'ISR000' SET @보험사코드 = ''
	 
	SELECT @사원코드		= ISNULL(@사원코드, '')
	SELECT @증권번호		= ISNULL(@증권번호, '')

	IF ISNULL(@계약자명,'') IN ('undefined','')    SET @계약자명   = '';
	IF ISNULL(@피보험자명,'') IN ('undefined','')  SET @피보험자명 = '';

	SELECT	A.보험사코드		AS 보험사코드
	 		,A.보험사명			AS 보험사명
	 		,A.증권번호			AS 증권번호
	 		,A.최종납입월도		AS 최종납입월도
	 		
	 		,A.계약상태
			,A.계약상태명
	 		,A.계약일자			AS 계약일자
	 		,A.수납상태
	 		,A.수금사원코드 
	 		,A.수금_사원명		AS 수금사원명
	 		--,A.수금_점포코드 
	 		,A.수금_직상점포	 
	 		,A.상품명	 
	 		,A.계약자명		 
			,A.주피보험자명   
	 		,A.원보험료		
	 		,A.최종납입회차	 
			,A.납입주기
	 		,A.납기명			AS 납입기간
	 		,A.보험기간			AS 보험기간			
	 		--,A.공유율
			,c.사업단명
	 		,C.본부명	
	 		,C.지점명	
	 		,C.센터명	
	 		,C.팀명		
	 		----,D.위촉일자
	 		--,(CASE WHEN D.위촉일자 <> '' THEN dbo.UFN_GET_위촉차월수(D.사원코드,@계약년월종료+'01') ELSE 0 END) AS 위촉차월수

			--,A.모집사원코드
			--,A.모집_사원명 as 모집사원명
			--,a.상품종류
	FROM	계약마스터_통계_미유지V A (NOLOCK)  --계약마스터_미유지V AS A
	INNER JOIN	
			F_ORG_TopDown(@점포코드) AS C 
	ON		A.수금_직상점포 = C.점포코드
	--INNER JOIN	
	--		사원마스터 AS D(nolock) 
	--ON		A.수금사원코드 = D.사원코드
	WHERE	--A.계약일자 BETWEEN @계약년월시작+'01' AND @계약년월종료+'31'
	 	A.계약일자 BETWEEN @최종납입월도시작+'01' AND @최종납입월도종료+'31'
	--AND		A.최종납입회차 BETWEEN @시작회차 AND @종료회차
	AND		A.수납상태 = @수납상태  -- IN ('연체','실효예정','실효')
	--AND		A.계약상태 = (CASE WHEN @수납상태 = '실효' THEN 'C07' ELSE 'C01' END)
	AND		(CASE WHEN @사원코드 = '' THEN '' ELSE A.수금사원코드 END) = @사원코드
	AND		(CASE WHEN @증권번호 = '' THEN '' ELSE A.증권번호 END) = @증권번호	     
	AND		A.보험사코드 LIKE @보험사코드 +'%'
	AND		A.계약자명 LIKE	@계약자명+'%'
	AND		A.주피보험자명 LIKE	@피보험자명+'%'
	-- 2020.05.12 손혜진 추가
	--AND		A.상품종류 LIKE @상품종류 +'%'
	--ORDER BY A.수금_직상점포, A.보험사코드, A.수금사원코드, A.계약일자, A.증권번호
	-- order by C.순서3 
END
 