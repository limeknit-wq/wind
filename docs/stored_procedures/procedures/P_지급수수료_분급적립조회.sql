





/***************************************************************
-- 작성일	:	2019.04.02
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 분급적립 조회 화면 : (PayDistributeS.xfdl) 

-- 변경이력	: 
-- 참고사항	: 분급적립 자료 조회

-- Drop Proc P_지급수수료_분급적립조회

-- EXEC P_지급수수료_분급적립조회 '201811','201811','0000000001','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_분급적립조회]
  @시작지급년월     VARCHAR(6)  = '',
  @종료지급년월     VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE @점포레벨       INT = 0   
       ,@업적년월       VARCHAR(6) = ''
	   ,@이전업적년월   VARCHAR(6) = ''
	   ,@업적년월말일자 VARCHAR(8) = '';

   --업적년월 말일자
   SET @업적년월 = LEFT(@종료지급년월,6);
   
 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL, 	
 	[사원코드]        [VARCHAR](10) NULL,
 	[점포코드]        [VARCHAR](10) NULL,
 	[분급대상자사원코드]  [VARCHAR](10) NULL,
	[위촉일자]        [VARCHAR](8) NULL,
	[해촉일자]        [VARCHAR](8) NULL,    --사원 해촉일자
	[위촉차월수]      [INT] DEFAULT 0,	
	[해촉차월수]      [INT] DEFAULT 0,
	[직급코드]        [VARCHAR](10) NULL,
	[직책코드]        [VARCHAR](10) NULL,
	
	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지사코드]        [VARCHAR](10) NULL,
 	[지사명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL,

	--SP별 추가되는 항목
	[직책변경일자]        [VARCHAR](10) NULL,
	[구분]                [VARCHAR](20) NULL,
	[TA]                  [NUMERIC](18, 0) DEFAULT 0,
    [타생보TA]            [NUMERIC](18, 0) DEFAULT 0,
	[PBI]                 [NUMERIC](18, 0) DEFAULT 0,
	[MB]                  [NUMERIC](18, 0) DEFAULT 0,
	[MP오버라이드]        [NUMERIC](18, 0) DEFAULT 0,
	[타생보MP오버라이드]  [NUMERIC](18, 0) DEFAULT 0,
	[타손보MP오버라이드]  [NUMERIC](18, 0) DEFAULT 0,
	[타생보MB]            [NUMERIC](18, 0) DEFAULT 0
 )

 CREATE TABLE #임시결과(
 	[지급년월]             [VARCHAR](6)  NULL, 	
 	[사원코드]             [VARCHAR](10) NULL, 	
 	[분급대상자사원코드]   [VARCHAR](10) NULL,	
	[구분]                 [VARCHAR](20) NULL,	
	[TA]                   [NUMERIC](18, 0) DEFAULT 0,
    [타생보TA]             [NUMERIC](18, 0) DEFAULT 0,
	[PBI]                  [NUMERIC](18, 0) DEFAULT 0,
	[MB]                   [NUMERIC](18, 0) DEFAULT 0,
	[MP오버라이드]         [NUMERIC](18, 0) DEFAULT 0,
	[타생보MP오버라이드]   [NUMERIC](18, 0) DEFAULT 0,
	[타손보MP오버라이드]   [NUMERIC](18, 0) DEFAULT 0,
	[타생보MB]             [NUMERIC](18, 0) DEFAULT 0
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      1. 적립금 자료 조회 (시작)    
    ******************************************************************************************************/
   --1.[증권번호별 TABLE] 신인정착수당TA(MT00025),타생보TA 분급적립(MT00027) 적립
   INSERT #임시결과(지급년월, 사원코드, 분급대상자사원코드, 구분, TA, 타생보TA)
   SELECT 지급년월, 사원코드, 사원코드 AS 분급대상자사원코드, 
          '분급적립' AS 구분,
           SUM(CASE WHEN 수수료코드 = 'MT00025' THEN 지급액 ELSE 0 END) AS TA,
		   SUM(CASE WHEN 수수료코드 = 'MT00027' THEN 지급액 ELSE 0 END) AS 타생보TA
     FROM Pay_지급수수료_증권번호별항목 (NOLOCK) 
    WHERE 지급년월 BETWEEN @시작지급년월 AND @종료지급년월
      AND 수수료코드 IN ('MT00025','MT00027')
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE 사원코드  END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)	
    GROUP BY 지급년월, 사원코드

   --2.[인명별 TABLE] 적립자료 추출
   INSERT #임시결과(지급년월, 사원코드, 분급대상자사원코드, 구분, PBI, MB, MP오버라이드, 타생보MP오버라이드, 타손보MP오버라이드, 타생보MB)
   SELECT 지급년월, 사원코드, 기여자사원코드 AS 분급대상자사원코드, 
          구분,
          SUM(CASE WHEN 수수료코드 = 'MT00002' THEN 지급액 ELSE 0 END) AS PBI,
		  SUM(CASE WHEN 수수료코드 = 'MT00005' THEN 지급액 ELSE 0 END) AS MB,
		  SUM(CASE WHEN 수수료코드 = 'MT00009' THEN 지급액 ELSE 0 END) AS MP오버라이드,
		  SUM(CASE WHEN 수수료코드 = 'MT00010' THEN 지급액 ELSE 0 END) AS 타생보MP오버라이드,
		  SUM(CASE WHEN 수수료코드 = 'MT00011' THEN 지급액 ELSE 0 END) AS 타손보MP오버라이드,
		  SUM(CASE WHEN 수수료코드 = 'MT00014' THEN 지급액 ELSE 0 END) AS 타생보MB
     FROM Pay_지급수수료_인명별항목 (NOLOCK) 
    WHERE 지급년월 BETWEEN @시작지급년월 AND @종료지급년월
	  AND 수수료코드 IN ('MT00002','MT00005','MT00009','MT00010','MT00011','MT00014')
      AND 구분 = '분급적립'
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE 기여자사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드      END)	
     GROUP BY 지급년월, 사원코드, 기여자사원코드, 구분


   --3.사원별 합산
   INSERT #결과(지급년월, 사원코드, 분급대상자사원코드, 구분, TA, 타생보TA, PBI, MB, MP오버라이드, 타생보MP오버라이드, 타손보MP오버라이드, 타생보MB)
   SELECT 지급년월, 사원코드, 분급대상자사원코드, 구분,
           SUM(TA), SUM(타생보TA), SUM(PBI), SUM(MB), SUM(MP오버라이드), SUM(타생보MP오버라이드), SUM(타손보MP오버라이드), SUM(타생보MB)
     FROM #임시결과
	GROUP BY 지급년월, 사원코드, 분급대상자사원코드, 구분

   DROP TABLE #임시결과;

   --4.사원코드의 직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
		 ,A.직책변경일자 = B.시작년월+'01'
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                         AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --3.해촉일자/해촉차월수 설정 (※수당지급하는 년월기준임)  
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드,@업적년월+'01') END)		 
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      1. 적립금 자료 조회 (끝)
    ******************************************************************************************************/
	
	
   /******************************************************************************************************
                                      2. 조직정보 미매칭 재설정 (시작)
    ******************************************************************************************************/
   --2-1.하위대상자 기준 조직 정보 설정
   UPDATE A
      SET A.점포코드 = ISNULL(B.직상점포코드,'')
	     ,A.본부코드 = B.본부
	     ,A.본부명   = B.본부명
		 ,A.지사코드 = B.지사
		 ,A.지사명   = B.지사명		 
		 ,A.지점코드 = B.지점
		 ,A.지점명   = B.지점명
		 ,A.팀코드   = B.팀
		 ,A.팀명     = B.팀명
     FROM #결과 A
		  INNER JOIN 사원점포변경이력_시점별V B  ON A.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --2-2.현재조직으로 설정
   UPDATE A
      SET A.점포코드 = ISNULL(B.팀,'')   --mentor이므로 팀코드
	     ,A.본부코드 = B.본부
	     ,A.본부명   = B.본부명
		 ,A.지사코드 = B.지사
		 ,A.지사명   = B.지사명		 
		 ,A.지점코드 = B.지점
		 ,A.지점명   = B.지점명
		 ,A.팀코드   = B.팀
		 ,A.팀명     = B.팀명
     FROM #결과 A
		  INNER JOIN 사원마스터V B  ON A.사원코드 = B.사원코드
   WHERE ISNULL(A.본부코드,'') = ''

   --2-3.본보/지점/팀 선택 조회시  
   IF @점포코드 <> '0000000001' 
   BEGIN
        -- 채널(1)-X, 본부(2)-사용, 사업단(3)-X, 지사(4)-X, 지점(5)사용, 팀(6)사용
   	    SELECT @점포레벨 = 점포레벨 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = @점포코드;

		IF @점포레벨 = 2  DELETE FROM #결과 WHERE 본부코드 <> @점포코드;
		IF @점포레벨 = 5  DELETE FROM #결과 WHERE 지점코드 <> @점포코드;
		IF @점포레벨 = 6  DELETE FROM #결과 WHERE 팀코드 <> @점포코드;
   END
   /******************************************************************************************************
                                      2. 조직정보 미매칭 재설정 (끝)
    ******************************************************************************************************/

   --9.결과 조회
   SELECT A.지급년월, A.사원코드, B.사원명, 
		  A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
		  A.분급대상자사원코드, F.사원명 AS 분급대상자사원명,
          A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  A.구분, A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명,
		  A.TA, A.타생보TA, A.PBI, A.MB, A.MP오버라이드, A.타생보MP오버라이드, A.타손보MP오버라이드, A.타생보MB
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B  (NOLOCK) ON A.사원코드 = B.사원코드
		  LEFT OUTER JOIN SY_HRCODE D   (NOLOCK) ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
		  LEFT OUTER JOIN 사원마스터 F  (NOLOCK) ON A.분급대상자사원코드 = F.사원코드
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드
END



