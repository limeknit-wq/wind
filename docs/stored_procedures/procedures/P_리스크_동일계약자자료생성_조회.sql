-- =============================================
-- Author:		박지영
-- Create date: 2020.03.19
-- Description:	동일계약자분산계약

-- select * from 리스크_동일계약자_통계
-- EXEC [dbo].[P_리스크_동일계약자자료생성_조회] 'A', '0000000000', '202002', 'M000071', '', '2', '2', ''
-- =============================================
CREATE procedure [dbo].[P_리스크_동일계약자자료생성_조회]
(
  @구분		varchar(1) = ''
 , @점포코드	varchar(10) = ''
 , @기준년월	varchar(8) = ''
 , @사원코드	varchar(8) = ''
 , @진행상태	varchar(10) = ''
 , @사유등록	varchar(10) = ''
 , @인사유의자	varchar(10) = ''
 , @관심계약	varchar(10) = ''
 , @계약자		varchar(80) = ''
)
as
begin

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @진행상태 = '99'  --본사승인 제외 기본검색
	BEGIN
		IF @구분 = 'A' -- A: 모집사원기준 조회  
		BEGIN
			SELECT  A.일련번호
					, B.사업단명
					, B.본부명
					, B.지점명
					, B.지점
					, B.센터명
					, B.팀명
					, B.재직구분명 AS 재직구분
					, B.사원명
					, A.수금사원코드 AS 사원코드
					, A.진행상태
					, A.인사유의자여부 AS 인사유의자
					, A.사유등록
					, A.전전월해당유무
					, A.직전월해당유무
					, A.동일계약자수
					, A.동일계약건수 AS 계약총건수
					, A.정상
					, A.실효
					, A.해약
					, A.해지 
					, A.반송
					, A.청약철회
					, 0 AS CHK
			FROM 리스크_동일계약자_통계 AS A
			INNER JOIN 
					사원마스터V AS B 
			ON		A.수금사원코드 = B.사원코드 
			INNER JOIN 
					F_ORG_TopDown(@점포코드) AS G 
			ON		A.직상점포코드 = G.점포코드 
			WHERE  A.구분 = @구분 
			--AND A.동일계약자수 > 1
			AND A.기준년월 = @기준년월
			AND A.수금사원코드 LIKE '%'+@사원코드+'%'
			AND	(
				(@사유등록 = '1' AND ISNULL(A.사유등록,'') <> '')
				OR
				(@사유등록 = '2' AND ISNULL(A.사유등록, '') = '')
				OR
				(ISNULL(@사유등록,'') = '' AND 1=1)
				)
			AND	(
				(@인사유의자 = '1' AND 인사유의자여부 = 'Y')
				OR
				(@인사유의자 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
				OR
				(ISNULL(@인사유의자,'') = '' AND 1=1)
			)
			AND	 ISNULL(A.진행상태, '')  <> '04' --본사승인
			ORDER BY G.순서3 
		END
	END
		
	ELSE --진행상태 변경 후 검색
	BEGIN
		IF @구분 = 'A' -- A: 모집사원기준 조회  
		BEGIN
			SELECT  A.일련번호
					, B.사업단명
					, B.본부명
					, B.지점명
					, B.지점
					, B.센터명
					, B.팀명
					, B.재직구분명 AS 재직구분
					, B.사원명
					, A.수금사원코드 AS 사원코드
					, A.진행상태
					, A.인사유의자여부 AS 인사유의자
					, A.사유등록
					, A.전전월해당유무
					, A.직전월해당유무
					, A.동일계약자수
					, A.동일계약건수 AS 계약총건수
					, A.정상
					, A.실효
					, A.해약
					, A.해지
					, A.반송
					, A.청약철회
					, 0 AS CHK
			FROM 리스크_동일계약자_통계 A
			INNER JOIN 
					사원마스터V B 
			ON		A.수금사원코드 = B.사원코드 
			INNER JOIN 
					F_ORG_TopDown(@점포코드) G 
			ON		A.직상점포코드 = G.점포코드 
			WHERE  A.구분 = @구분 
			--AND A.동일계약자수 > 1
			AND A.기준년월 = @기준년월
			AND A.수금사원코드 LIKE '%'+@사원코드+'%'
			AND	(
				(@사유등록 = '1' AND ISNULL(A.사유등록,'') <> '')
				OR
				(@사유등록 = '2' AND ISNULL(A.사유등록, '') = '')
				OR
				(ISNULL(@사유등록,'') = '' AND 1=1)
				)
			AND	(
				(@인사유의자 = '1' AND 인사유의자여부 = 'Y')
				OR
				(@인사유의자 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
				OR
				(ISNULL(@인사유의자,'') = '' AND 1=1)
			)
			AND	ISNULL(A.진행상태, '') LIKE @진행상태+'%'
			ORDER BY G.순서3 
		END
	END
	

	IF @구분 = 'B' -- B: 계약자명 기준 조회  
	BEGIN
		SELECT	 A.일련번호
				, G.사업단명
				, G.본부명
				, G.지점명
				, G.지점
				, A.계약자명 AS 계약자
				, A.동일계약자수 AS 분산모집자수
				, A.동일계약건수 AS 계약총건수
				, A.정상
				, A.실효
				, A.해약
				, A.해지 
				, A.반송
				, A.청약철회
		FROM 리스크_동일계약자_통계 A 
		INNER JOIN 
				F_ORG_TopDown(@점포코드) G 
		ON		A.수금지점코드 = G.점포코드 
		WHERE  A.구분 = @구분
		AND A.동일계약자수 > 1
		AND A.기준년월 = @기준년월
		AND A.계약자명 LIKE '%'+@계약자+'%'
		ORDER BY G.순서3
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END