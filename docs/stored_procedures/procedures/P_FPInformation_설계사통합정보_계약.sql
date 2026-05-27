-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.17
-- DescriptiON:	설계사통합정보_계약

-- EXEC P_FPInformation_설계사통합정보_계약 '201973','2016'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPInformation_설계사통합정보_계약]
@사원코드		AS NVARCHAR(10)
, @당해년도		AS NVARCHAR(4)
AS
BEGIN
	
	SET NOCOUNT ON;

    SELECT	'장기'				AS 구분
	,		A.보험사코드
	,		A.보험사명

	,		A.증권번호
	,		A.계약자명
	,		A.주피보험자명
	,		A.계약일자
	,		A.보험기간
	,		A.원보험료			AS 보험료
	,		A.납입주기			AS 납입방법
	,		''					AS 차량번호

	,		A.계약상태_원수사
	,		A.지사_계약상태명		AS 계약상태_지사

	,		C.NM_CODE				AS 접수정산
	
	,		A.보험가입금액
	
	,		A.월납P
	,		A.총환산P
	,		A.최종납입월도
	,		A.최종납입일
	
	,		A.최종납입회차		AS 납입회차

	,		A.상품명
	 

	,		A.모집사용인코드
	--,		A.모집사원코드
	,		A.모집_사원명
	--,		A.모집_본부명
	--,		A.모집_지사명
	,		A.모집_지점명

	,		A.관리인사용인코드
	--,		A.관리사원코드
	,		A.관리_사원명
	--,		A.관리_본부명
	--,		A.관리_지사명
	,		A.관리_지점명


	FROM	계약마스터2v   A
			INNER JOIN SY_HRCODE C ON CL_CODE = 'IS88' and CD_CODE = a.접수상태
			
	WHERE	A.증권번호 <> ''
	AND		A.계약일자 LIKE @당해년도 +'%'
	AND		(A.계약구분 = '장기' or isnull(a.보종코드, '없음') in ('없음','생종','생보','생연','생저','생단','손보','손연','손저','손재','손실','일시','기타'))
	AND		A.관리사원코드 = @사원코드

	UNION ALL

	SELECT	'일반'				AS 구분
	,		A.보험사코드
	,		A.보험사명

	,		A.증권번호
	,		A.계약자명
	,		A.주피보험자명
	,		A.계약일자
	,		A.보험기간
	,		A.원보험료			AS 보험료
	,		A.납입주기			AS 납입방법
	,		''					AS 차량번호

	,		A.계약상태_원수사
	,		A.지사_계약상태명		AS 계약상태_지사

	,		C.NM_CODE				AS 접수정산
	
	,		A.보험가입금액
	
	,		A.월납P
	,		A.총환산P
	,		A.최종납입월도
	,		A.최종납입일
	
	,		A.최종납입회차		AS 납입회차

	,		A.상품명
	 

	,		A.모집사용인코드
	--,		A.모집사원코드
	,		A.모집_사원명
	--,		A.모집_본부명
	--,		A.모집_지사명
	,		A.모집_지점명

	,		A.관리인사용인코드
	--,		A.관리사원코드
	,		A.관리_사원명
	--,		A.관리_본부명
	--,		A.관리_지사명
	,		A.관리_지점명


	FROM	계약마스터2v   A
			INNER JOIN SY_HRCODE C ON CL_CODE = 'IS88' and CD_CODE = a.접수상태
			
	WHERE	A.증권번호 <> ''
	AND		A.계약일자 LIKE @당해년도 +'%'
	AND		(A.계약구분 = '일반' OR A.보종코드 = '일반')
	AND		A.관리사원코드 = @사원코드


	UNION ALL

	SELECT  '자동차'				 AS 구분
			, A.보험사코드
			, isnull(s1.NM_CODE, '') AS 보험사명

			, A.증권번호
			, A.계약자			AS 계약자명
			, A.피보험자		AS 주피보험자명

						
			, A.계약일자
			, ''				AS 보험기간	

			, A.보험료
			, ''				AS 납입방법
			, 차량번호
			, ''				AS 계약상태_원수사
			, ''				AS 계약상태_지사
			, ''				AS 접수정산
			, 0					AS 보험가입금액
			, 0					AS 월납P
			, 0					AS 총환산P
			, ''				AS 최종납입월도
			, ''				AS 최종납입일
			, 0					AS 납입회차

			, A.상품명
		 

			, A.모집사용인코드	AS 모집사용인코드
			--, A.모집사원코드
			, B2.사원명			AS 모집_사원명
			, B2.지점명			AS 모집_지점명

			, A.관리사용인코드	AS 관리인사용인코드
			--, A.관리사원코드
			, B.사원명			AS 관리_사원명
			, B2.지점명			AS 관리_지점명
			


	FROM	계약마스터_자동차	a
			inner join 사원마스터v	b	on a.관리사원코드 = b.사원코드
			inner join 사원마스터v	b2	on a.모집사원코드 = b2.사원코드
			left outer join SY_HRCODE s1 on s1.CL_CODE = 'IS01' and s1.CD_CODE = a.보험사코드

	WHERE	A.증권번호 <> ''
	AND		A.모집사원코드 = @사원코드
	AND		A.계약일자 LIKE @당해년도 +'%'

	
	


END

