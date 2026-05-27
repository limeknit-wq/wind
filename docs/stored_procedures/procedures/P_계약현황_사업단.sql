-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.12
-- Description:	계약현황(사업단)
-- EXEC P_계약현황_사업단 '0000000000','20000101','99991231','','','','장기','','','증권번호','320200294450'
-- =============================================
CREATE PROCEDURE [dbo].[P_계약현황_사업단]
  @점포코드		VARCHAR(10) = ''
, @시작일자		VARCHAR(10) = ''
, @종료일자		VARCHAR(10) = ''
, @수금사원		VARCHAR(10) = ''
, @모집사원		VARCHAR(10) = ''
, @보험사코드	VARCHAR(10) = ''
, @계약구분		VARCHAR(10) = ''
, @계약상태		VARCHAR(10) = ''
, @수납상태		VARCHAR(10) = ''
, @검색구분		VARCHAR(10) = ''
, @검색어		VARCHAR(10) = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @보험사코드 = 'ISR100' SET @보험사코드 = 'ISR1'
	IF @보험사코드 = 'ISR200' SET @보험사코드 = 'ISR2'

	SET @검색어 = ISNULL(@검색어,'');

	SELECT  A.수금사원코드,A.수금사원명,A.모집사원코드,A.모집사원명,A.보험사명
			,CASE WHEN ISNULL(보험사코드,'') LIKE 'ISR1%' THEN '생보'
				  WHEN ISNULL(보험사코드,'') LIKE 'ISR2%' THEN '손보'
				  ELSE ''
			 END AS 보험사구분
			,A.증권번호,A.계약상태, A.계약상태명, A.계약상세상태, C.NM_CODE AS 계약상세상태명,A.수납상태,A.납입방법,A.계약일자,A.계약자,A.피보험자
			,A.상품명,A.납입회차,A.상태변경일자 AS 계약상태변경일자
			,A.납입보험료,A.환산보험료,A.조정환산액,A.상품종류,A.만기일자,A.보험만기,A.보험만기구분,A.납입기간,A.납입구분
			,A.자동차번호,A.조직명,A.경과회차,A.최종납입월도,A.최종납입일자,A.계약코드
			,A.사업단명,A.본부명,A.지점명,A.센터명,A.팀명,A.계약구분,A.보험사코드,A.비고,A.DB계약적용여부,A.보종코드,A.보종상세 
			,A.이체일자
	into	#계약현황GA
	FROM    계약마스터_GA_2V AS A (NOLOCK)
	INNER JOIN
			DBO.F_ORG_TOPDOWN(@점포코드) AS B
	ON      A.수금_직상점포 = B.점포코드
	LEFT OUTER JOIN
			SY_HRCODE C
	ON		A.상세상태분류 = C. CL_CODE
	AND		A.계약상세상태 = C.CD_CODE 
	WHERE   A.계약일자 BETWEEN @시작일자 AND @종료일자
	AND		(CASE WHEN @검색구분 = '증권번호' AND @검색어 <> '' THEN 증권번호 ELSE '' END = @검색어
			or CASE WHEN @검색구분 = '증권번호' AND @검색어 <> '' THEN 구증권번호 ELSE '' END = @검색어
			)
	AND		A.수금사원코드	LIKE @수금사원 +'%'
	AND		A.모집사원코드	LIKE @모집사원 +'%'
	AND		A.보험사코드	LIKE @보험사코드 +'%'
	AND		A.계약상태		LIKE @계약상태 +'%'
	AND		A.수납상태		LIKE @수납상태 +'%'
	AND		CASE WHEN @검색구분 = '계약자명' AND @검색어 <> '' THEN 계약자 ELSE '' END = @검색어
	AND		CASE WHEN @검색구분 = '피보험자명' AND @검색어 <> '' THEN 피보험자 ELSE '' END = @검색어
	
	if @계약구분 = '장기' delete from #계약현황GA where 계약구분 in ('자동차','일반')
	if @계약구분 = '일반' delete from #계약현황GA where 계약구분 <> '일반'

	select * from #계약현황GA

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
