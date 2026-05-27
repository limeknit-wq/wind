


/************************************************************************
                     사원_예치적립율 조회

-- 변경이력
-- 작성일자 : 2021.06.16 백성흠

-- EXEC P_위험예치적립_조회 '202106','','0000000003','','';
*************************************************************************/
CREATE PROCEDURE [dbo].[P_위험예치적립_조회]
(
     @업적년월     VARCHAR(6) = ''
    ,@사원코드     VARCHAR(10) = ''
    ,@본부코드     VARCHAR(10) = ''
    ,@지사코드     VARCHAR(10) = ''
    ,@지점코드     VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE
         @MSG        VARCHAR(500) = ''
        ,@S마감여부  VARCHAR(1)  = 'F'

    --기본값 : 메가리치(0000000003) 설정
    IF @본부코드 IN ('','undefined') SET @본부코드 = '0000000003';
    IF @지사코드 IN ('','undefined') SET @지사코드 = '';
    IF @지점코드 IN ('','undefined') SET @지점코드 = '';

    --마감체크
    SELECT @S마감여부 = ISNULL(위험예치적립율마감,'F')
	  FROM 마감마스터 (NOLOCK) 
	 WHERE 마감년월 = @업적년월 
	   AND 본부코드 = @본부코드


    IF NOT EXISTS(SELECT 'X' FROM 사원_예치적립율 (NOLOCK) WHERE 업적년월 = @업적년월 AND 본부코드 = @본부코드)
    BEGIN
        SET @MSG = '해당 업적년월['+@업적년월+']에 등록된 데이터가 없습니다, 먼저 [전월복사] 바랍니다.'
        Raiserror(@MSG,16, 1, '', '', '')
        RETURN
    END

	--1.사원 조회시
	---------------------------------------------------------------------//시작
    IF @사원코드 <> ''
    BEGIN    
         SELECT A.업적년월,A.사원코드, B.사원명
		       ,A.적립율, A.적립금한도액
			   ,A.비고
			   ,A.등록자, C.사원명 AS 등록자명
			   ,CONVERT(VARCHAR(120),A.시스템일자,120) AS 등록일자
			   ,A.수정자
			   ,CONVERT(VARCHAR(120),A.수정일자 ,120)   AS 수정일자           
               ,B.입사일자
			   ,B.위촉일자
			   ,B.재직구분명
		       ,ISNULL(B.사업단,'')    AS 본부코드
               ,ISNULL(B.사업단명,'')  AS 본부명
		       ,ISNULL(B.본부,'')      AS 지사코드
		       ,ISNULL(B.본부명,'')    AS 지사명
		       ,ISNULL(B.지점,'')      AS 지점코드
		       ,ISNULL(B.지점명,'')    AS 지점명
			   ,@S마감여부 AS 마감여부
			   ,A.신규등록자
			   ,(CASE WHEN B.퇴직일자 <> '' THEN B.퇴직일자 ELSE B.해촉일자 END) AS 퇴사일자
			   ,dbo.UFN_GET_위촉차월수(A.사원코드,A.업적년월) AS 위촉차월수
          FROM 사원_예치적립율 A (NOLOCK)
		       INNER JOIN 사원마스터V AS B (NOLOCK) ON A.사원코드 = B.사원코드 
			   LEFT OUTER JOIN 사원마스터 AS C (NOLOCK) ON A.등록자 = C.사원코드 
         WHERE A.업적년월 = @업적년월
           AND A.본부코드 = @본부코드
		   AND A.사원코드 = @사원코드

        RETURN
    END
	---------------------------------------------------------------------//끝
	

	--2.조직 및 전체 조회시
	---------------------------------------------------------------------//시작
   SELECT A.업적년월,A.사원코드, B.사원명
		       ,A.적립율, A.적립금한도액
			   ,A.비고
			   ,A.등록자, C.사원명 AS 등록자명
			   ,CONVERT(VARCHAR(120),A.시스템일자,120) AS 등록일자
			   ,A.수정자
			   ,CONVERT(VARCHAR(120),A.수정일자 ,120)   AS 수정일자           
               ,B.입사일자
			   ,B.위촉일자
			   ,B.재직구분명
		       ,ISNULL(B.사업단,'')    AS 본부코드
               ,ISNULL(B.사업단명,'')  AS 본부명
		       ,ISNULL(B.본부,'')      AS 지사코드
		       ,ISNULL(B.본부명,'')    AS 지사명
		       ,ISNULL(B.지점,'')      AS 지점코드
		       ,ISNULL(B.지점명,'')    AS 지점명
			   ,@S마감여부 AS 마감여부
			   ,A.신규등록자
			   ,(CASE WHEN B.퇴직일자 <> '' THEN B.퇴직일자 ELSE B.해촉일자 END) AS 퇴사일자
			   ,dbo.UFN_GET_위촉차월수(A.사원코드,A.업적년월) AS 위촉차월수
      FROM 사원_예치적립율 A (NOLOCK)
		   INNER JOIN 사원마스터V AS B (NOLOCK) ON A.사원코드 = B.사원코드
		   LEFT OUTER JOIN 사원마스터 AS C (NOLOCK) ON A.등록자 = C.사원코드 
     WHERE A.업적년월 = @업적년월
       AND A.본부코드 = @본부코드	   
       AND ISNULL(B.본부,'') LIKE @지사코드 +'%'
       AND ISNULL(B.지점,'') LIKE @지점코드 +'%'
     ORDER BY A.사원코드,B.본부,B.입사일자
	---------------------------------------------------------------------//끝
END

