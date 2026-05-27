-- 신전산 MegaNet 반영 완료
-- =============================================
-- Author:		정경윤
-- Create date: 2018.06.26
-- Description:	 수수료계약엑셀업로드 - 조회

-- P_수수료계약업로드NEW_조회_메가리치 'S','202001','0000000003','M210004','', '', '','' 
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료계약업로드NEW_조회_메가리치](
	 @GBN		 VARCHAR(2)  = 'S' --조회
	,@적용월	 VARCHAR(8)  = ''
	,@본부코드	 VARCHAR(20) = ''
	,@등록자	 VARCHAR(15) = ''	
	,@사원코드	 VARCHAR(15) = ''
	,@증권번호	 VARCHAR(50) = ''
	,@보험사구분 VARCHAR(10) = ''
	,@보험사코드 VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT	CD_CODE 보험사코드,NM_CODE 보험사명,STR_RELATION2 보험사구분
	INTO	#보험사코드
	FROM	SY_HRCODE (nolock)
	WHERE	CL_CODE = 'IS01'
	AND		CD_CODE like @보험사코드 +'%'
	AND		STR_RELATION2 LIKE @보험사구분 +'%'

	IF @GBN = 'S' 
	BEGIN 
		SELECT	 A.적용월
				,B.사업단 AS 본부코드 
				,B.사업단명 AS 본부명
				,ISNULL(B.본부,'')  AS 지사코드
				,B.본부명           AS 지사명
				,ISNULL(B.지점,'')  AS 지점코드
				,B.지점명
				,ISNULL(B.센터,'')   AS 센터코드
				,ISNULL(B.센터명,'') AS 센터명
				,ISNULL(B.팀,'') AS 팀코드
				,B.팀명
				,A.수금사원 as 사원코드
				,(SELECT 사원명 FROM 사원마스터(NOLOCK) WHERE 사원코드 = A.수금사원) AS 사원명 
				,A.수수료직급
				,A.계약일자
				,A.보험사
				,C.보험사명
				,A.증권번호
				,A.상품종류
				,A.보험료
				,A.환산보험료
				,A.환산2차
				,A.환산3차
				,A.효율성적
				,A.상품명
				,A.납입방법
				,A.납입기간
				,A.계약상태
				,A.상태변경일자
				,A.종납회차
				,A.지급구분
				,A.분급회차
				,A.계약자
				,A.등록자
				,A.지급타입
		INTO	#수수료계약업로드_조회
		FROM	수수료계약업로드_메가리치 AS A (NOLOCK)
		INNER JOIN 
				사원마스터V	AS B (NOLOCK)
		ON		A.등록자 = B.사원코드
		AND		B.사업단 = @본부코드 
		INNER JOIN
				#보험사코드 AS C
		ON		(A.보험사 = C.보험사명) or (A.보험사 =C.보험사코드)
		WHERE	A.등록자 = @등록자 
		AND		A.적용월 = @적용월	
		 
		
		IF @사원코드 <> ''
			DELETE X FROM #수수료계약업로드_조회 X WHERE ISNULL(사원코드,'') <> @사원코드

		IF @증권번호 <> ''
			DELETE X FROM #수수료계약업로드_조회 X WHERE ISNULL(증권번호,'') <> @증권번호

		--결과 
		SELECT * FROM #수수료계약업로드_조회 
	END


END
