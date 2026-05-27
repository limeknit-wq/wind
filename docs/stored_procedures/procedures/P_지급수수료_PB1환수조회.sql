

/***************************************************************
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                PB I 환수 화면 : (PayPB1RefundPgm.xfdl) 

-- 변경이력	: 
-- 참고사항	: 증권번호별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_증권번호별항목)

-- Drop Proc P_지급수수료_PB1환수조회

-- EXEC P_지급수수료_PB1환수조회 '201901','201901','PB1','0000000001','','ISR112','','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_PB1환수조회]
  @시작지급년월     VARCHAR(6)  = '',
  @종료지급년월     VARCHAR(6)  = '',
  @조회구분  	    VARCHAR(50) = '',   --PBII(MT00003), Mentoring Bonus(MT00005), MP Override(MT00009),...
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '',  
  @보험사코드       VARCHAR(10) = '',  
  @증권번호         VARCHAR(50) = '',
  @상이자료조회     VARCHAR(1)  = '',  --Y:mlk와 mfs 지급액 상이건 조회, N : 모두 조회
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = ''
	   ,@업적년월       VARCHAR(6) = ''
	   ,@업적년월말일자 VARCHAR(8) = '';

   --수수료코드 매칭작업
   --참고: SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'
   SET @수수료코드 = 'MT00002';  --PBI(MT00002)

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@종료지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL,
    [업적년월]        [VARCHAR](6)  NULL,
 	[사원코드]        [VARCHAR](10) NULL,
 	[점포코드]        [VARCHAR](10) NULL,
 	[기여자사원코드]  [VARCHAR](10) NULL,
	[보험사코드]      [VARCHAR](10) NULL,
 	[증권번호]        [VARCHAR](50) NULL,
 	[계약상태]        [VARCHAR](50) NULL,
 	[회차]            [INT] DEFAULT 0,	
	[수수료코드]      [VARCHAR](50) NULL,
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0,
	[환수성적]        [NUMERIC](18, 0) DEFAULT 0,
 	[지급율]          [FLOAT] DEFAULT 0,
	[유지가감율]      [FLOAT] DEFAULT 0,
	[유지지급율]      [FLOAT] DEFAULT 0,
	[쉐어율]          [FLOAT] DEFAULT 0,
	[계약일자]        [VARCHAR](8) NULL,

 	[비고]            [VARCHAR](100) NULL,
	[seed구분]        [VARCHAR](1) DEFAULT 'N',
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
 	[팀명]            [VARCHAR](50) NULL
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      2. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장
   INSERT #결과(지급년월, 업적년월, 사원코드, 보험사코드, 수수료코드, 수수료명, 증권번호, 계약상태, 회차, 지급액, 지급율, 유지지급율, 쉐어율, 비고,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월
          ,CONVERT(VARCHAR(6),DATEADD(DD,-1,A.지급년월+'01'),112) AS 업적년월
          ,A.사원코드, A.보험사코드, A.수수료코드, A.수수료명, A.증권번호, A.계약상태, A.회차
          ,A.지급액, A.지급율, A.유지지급율, A.쉐어율, A.비고
		  ,B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_증권번호별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                               AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월 BETWEEN @시작지급년월 AND @종료지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
      AND   (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
   	      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)
		  
   --2.사원직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --3.해촉일자/해촉차월수 설정   
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, A.업적년월+'01') END) --※중요 : 업적년월기준으로 위촉차월수 계산함.
		 --,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, @업적년월+'01') END) --※중요 : 업적년월기준으로 위촉차월수 계산함.
		 
		 ,A.해촉차월수 = (CASE WHEN ISNULL(B.해촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, A.지급년월+'01') END)
		 --,A.해촉차월수 = (CASE WHEN ISNULL(B.해촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, @종료지급년월+'01') END)
		 ,A.seed구분   = ISNULL(B.시드,'N') 
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      2. 결과 조회 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (시작)
    ******************************************************************************************************/
   --1.계약일자 기준으로 유지가감율 설정
   UPDATE A 
      SET A.계약일자 = B.계약일자
    FROM #결과 A
	     INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = @보험사코드
		 
   --2.계약일자 기준으로 유지가감율 설정 : 12차월 이하자 기준 유지율 미적용
   UPDATE A 
      SET A.유지가감율 = dbo.UFN_GET_PB1유지가감율(사원코드,지급년월,계약일자)
     FROM #결과 A
	WHERE ISNULL(A.계약일자,'') <> ''
	  AND 위촉차월수 >= 13
	  AND 직책코드 NOT IN ('00021','00022')  --MP/AMP 유지가감율 미적용

   --3.환산성적 설정
   UPDATE A 
      SET A.환수성적 = ISNULL(B.MC_1차년도,0)
	 FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = @보험사코드
		                                   AND B.계약상태 IN ('C04','C05','C07','C08','C09')--C04(반송),C05(해지)C07(실효),C08(해약),C09(시효)
										   AND (LEFT(B.시작일자,6) = A.업적년월)  --업적년월에 계약상태 변경된 자료만
										   --AND (LEFT(B.시작일자,6) = @업적년월)  --업적년월에 계약상태 변경된 자료만
										   AND B.회차 <= 5  --1 ~ 5회차
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/


   --9.결과 조회
   SELECT A.지급년월, A.사원코드, A.점포코드, A.보험사코드, A.증권번호, A.계약상태, A.회차, A.수수료코드, A.수수료명,
          A.지급액, 
		  CONVERT(VARCHAR(5),(A.지급율 * 100)) AS 총지급율, 
		  CONVERT(VARCHAR(5),((A.지급율 + A.유지가감율) * 100)) AS 지급율, 
		  CONVERT(VARCHAR(5),(A.유지가감율 * 100)) AS 유지가감율, 
		  A.유지지급율, 
		  A.쉐어율, A.비고, A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, A.환수성적,
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  C.NM_CODE AS 보험사명,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명		 
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  INNER JOIN SY_HRCODE C (NOLOCK)        ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드

END

