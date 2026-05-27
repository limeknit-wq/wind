


/***************************************************************
-- 작성일	:	2019.05.01
-- 작성자	:	B.S.H
-- 설명		:	인사수수료 조회 화면 : (PayInSaBonus.xfdl) 

-- 변경이력	: 
-- 참고사항	: 

-- Drop Proc P_인사조직_기초데이터조회

-- EXEC P_인사조직_기초데이터조회 '201907','ADMIN'  
***************************************************************/
CREATE PROC [dbo].[P_인사조직_기초데이터조회]
  @지급년월         VARCHAR(6)  = '',
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE @점포레벨       INT = 0
       ,@TA건수         NUMERIC(10,0) = 0
	   ,@업적년월       VARCHAR(6) = ''
	   ,@이전업적년월   VARCHAR(6) = ''
	   ,@업적년월말일자 VARCHAR(8) = ''
	   ,@12회차업적년월 VARCHAR(6) = ''
	   ,@14회차업적년월 VARCHAR(6) = ''
	   ;

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);
      
   SET @12회차업적년월 = CONVERT(VARCHAR(6),DATEADD(MM,-12,@업적년월+'01'),112);
   SET @14회차업적년월 = CONVERT(VARCHAR(6),DATEADD(MM,-14,@업적년월+'01'),112);

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]         [VARCHAR](6)  NULL,
 	[사원코드]         [VARCHAR](10) NULL,	
 	[점포코드]         [VARCHAR](10) NULL,
					   
	[위촉일자]         [VARCHAR](8) NULL,
	[해촉일자]         [VARCHAR](8) NULL,
	[재직구분]         [VARCHAR](8) NULL,       --001(위촉),002(해촉),003(위촉대기)
	[재직상세]         [VARCHAR](10) NULL,
	[위촉차월수]       [INT] DEFAULT 0,	
	[해촉차월수]       [INT] DEFAULT 0,
	[직책차월수]       [INT] DEFAULT 0,	
	[직급코드]         [VARCHAR](10) NULL,
	[직책코드]         [VARCHAR](10) NULL,	
					   
	[도입자사원코드]   [VARCHAR](10) NULL,  --추천인사원코드
	[멘토사원코드]     [VARCHAR](10) NULL,
	[RM사원코드]       [VARCHAR](10) NULL,  
	[EP사원코드]       [VARCHAR](10) NULL,  
	[MP사원코드]       [VARCHAR](10) NULL, 
	[최초멘토사원코드] [VARCHAR](10) NULL,

	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL,
	[비고]            [VARCHAR](250) NULL,
				
	[입과여부]          [VARCHAR](5) DEFAULT '',
	[자격정지코드]      [VARCHAR](5) DEFAULT '',
	[자격정지]          [VARCHAR](200) DEFAULT '',
	[해촉대상자]        [VARCHAR](1) DEFAULT 'N',
	[신인정착구분]      [VARCHAR](10) DEFAULT '',    	
    
	[SSPLUS대상자]      [VARCHAR](30) NULL,	   --Y:SS+,Y/14: SS+/14차월 평가자,  N : SS, Y/14: SS/14차월 평가자

    [SS총지급액]        [NUMERIC](18, 0) DEFAULT 0,    
    [SS총환수액]        [NUMERIC](18, 0) DEFAULT 0,    
    [SSPLUS총지급액]    [NUMERIC](18, 0) DEFAULT 0,
    [SSPLUS총환수액]    [NUMERIC](18, 0) DEFAULT 0,
	[AA지급액]          [NUMERIC](18, 0) DEFAULT 0,
    [SS지급액]          [NUMERIC](18, 0) DEFAULT 0,   --SS월책정액
	[전년도소득]        [NUMERIC](18, 0) DEFAULT 0,	    
	[정착지원액]        [NUMERIC](18, 0) DEFAULT 0,
	[PB적립액]          [NUMERIC](18, 0) DEFAULT 0,
	[신인성과적립액]    [NUMERIC](18, 0) DEFAULT 0,
	[RISK적립액]        [NUMERIC](18, 0) DEFAULT 0,

	[유지MC13회차]      [NUMERIC](18, 0) DEFAULT 0,
	[NMC13회차]         [NUMERIC](18, 0) DEFAULT 0
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /**************************************************************************************************
	                        1.대상자 자료 추출 (시작)   
   ***************************************************************************************************/	
   --1.대상자 결과 저장
   INSERT #결과(지급년월,사원코드,위촉일자,해촉일자,재직구분,재직상세,도입자사원코드,위촉차월수,해촉차월수)
   SELECT @지급년월, A.사원코드, ISNULL(A.위촉일자,''),ISNULL(A.해촉일자,''),ISNULL(A.재직구분,''),ISNULL(A.재직상세,'')
	      ,도입자사원코드
		  ,dbo.UFN_GET_위촉차월수(A.사원코드, @지급년월+'01')
		  ,(CASE WHEN (ISNULL(A.해촉일자,'') = '') THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, @지급년월+'01') END)
     FROM 사원마스터 A (NOLOCK)              
	WHERE A.위촉일자 <> ''
	  AND LEFT(A.위촉일자,6) <= @지급년월  --수당지급년월
	  --AND LEFT(A.위촉일자,6) = '201901'  --수당지급년월
	  AND A.재직구분 <> '003'  --위촉대기 제외
	  AND A.재직상세 NOT IN ('106','107')  --미위촉퇴사(106),위촉취소(107) 제외
	  AND A.사원코드 NOT IN ('ADMIN','000000')
	  --AND A.사원코드 = '000729'
	
   --2.권한(직책),직급, 조직정보 : 업적년월 기준 반영
   ------------------------------------------------------------------------------------//시작
   --2-1.업적년월 이전 위촉자 직책 설정
   UPDATE A
      SET A.직책코드 = ISNULL(B.직책코드,'')
	     ,A.직급코드 = ISNULL(B.직급코드,'')
     FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
    WHERE LEFT(A.위촉일자,6) <= @업적년월

   --2-2.지급년월 위촉자 직책 설정
   UPDATE A
      SET A.직책코드 = ISNULL(B.직책코드,'')
	     ,A.직급코드 = ISNULL(B.직급코드,'')
     FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@지급년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
    WHERE LEFT(A.위촉일자,6) = @지급년월

   --2-3.OM 삭제
   DELETE FROM #결과 WHERE 직책코드 = '00024';
   ------------------------------------------------------------------------------------//끝	   

   --3.[SpecialSubsidy지급액] 설정
   -- 04 : SpecialSubsidy(SpecialSubsidyAmount), 03 : 전년도소득, 02 : StopQualifications(자격정지자), 05 : MentorAAAmount(멘토조직육성AA 지급액)
   ------------------------------------------------------------------------------------//시작
   UPDATE A
      SET A.SSPLUS대상자 = 'N'  --SS대상자
	     ,A.SS지급액 = (CASE WHEN ISNULL(B.FACT1,'') = '' THEN 0
                             ELSE CONVERT(NUMERIC(18,0),REPLACE(REPLACE(REPLACE(B.FACT1,'','0'),',',''),'/',''))
                             END)
     FROM #결과 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = '04'
   
   UPDATE A
      SET A.전년도소득 = (CASE WHEN ISNULL(B.FACT1,'') = '' THEN 0
		                       ELSE CONVERT(NUMERIC(18,0),REPLACE(REPLACE(REPLACE(B.FACT1,'','0'),',',''),'/',''))
				               END)
     FROM #결과 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = '03'

   UPDATE A
      SET A.자격정지코드 = LTRIM(RTRIM(B.FACT1))
         ,A.자격정지    =  LTRIM(RTRIM(B.FACT2)) +'~'+LTRIM(RTRIM(B.FACT3))
     FROM #결과 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = '02'

   UPDATE A
      SET A.AA지급액 = (CASE WHEN ISNULL(B.FACT1,'') = '' THEN 0
		                     ELSE CONVERT(NUMERIC(18,0),REPLACE(REPLACE(REPLACE(B.FACT1,'','0'),',',''),'/',''))
				             END)
     FROM #결과 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = '05'
										  										 
   --4-1.[신인정착구분(E00005)] 설정
   UPDATE A
      SET A.신인정착구분 = LTRIM(RTRIM(B.FACT1))         
     FROM #결과 A
	      INNER JOIN 사원_기타관리요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = 'E00005'

   --4-2.[입과여부(EduYN)] 설정
   UPDATE A
      SET A.입과여부 = LTRIM(RTRIM(B.FACT1))         
     FROM #결과 A
	      INNER JOIN 사원_기타관리요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = 'EduYN'


   --5.	[SSPLUS대상자] 설정 :  Y:SS+,Y/14: SS+/14차월평가자,  N : SS, N/14: SS/14차월평가자
   -----------------------------------------------------------------------------------//시작
   --SS/SS+ 14차월 평가자 설정
   UPDATE A
      SET A.SSPLUS대상자 = (CASE WHEN B.구분코드 = '07' AND LTRIM(RTRIM(B.Fact1)) = 'N' AND ISNULL(LTRIM(RTRIM(B.Fact4)),'') = 'Y' THEN 'N'+'/'+ ISNULL(LTRIM(RTRIM(B.Fact5)),'')  --SS/14차월평가자
	                             WHEN B.구분코드 = '07' AND LTRIM(RTRIM(B.Fact1)) = 'Y' AND ISNULL(LTRIM(RTRIM(B.Fact4)),'') = ''  THEN 'Y'   --SS+대상자
	                             WHEN B.구분코드 = '07' AND LTRIM(RTRIM(B.Fact1)) = 'Y' AND ISNULL(LTRIM(RTRIM(B.Fact4)),'') = 'Y' THEN 'Y'+'/'+ ISNULL(LTRIM(RTRIM(B.Fact5)),'')  --SS+/14차월평가자
								 ELSE A.SSPLUS대상자
								 END)
     FROM #결과 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = '07'
   -----------------------------------------------------------------------------------//끝
   /**************************************************************************************************
	                        1.대상자 자료 추출 (끝)   
   ***************************************************************************************************/	
   
   /**************************************************************************************************
	                        2.신인정착 TA 자동생성 (시작)  
    --신인정착 TA 자동생성(※ 2019.06월 위촉자부터 자동생성) 
   ***************************************************************************************************/	
   IF @업적년월 >= '201906'
   BEGIN
       --업적년월 위촉자중에 TA 설정값이 없으면 자동 생성
       SELECT @TA건수 = COUNT(*)
         FROM #결과 
        WHERE LEFT(위촉일자,6) = @업적년월
          AND 직책코드 IN ('00025','00027','00032')  --FP대상자(Mentee(00025),일반(00027),독립(00032)) 대상자
          AND 신인정착구분 = 'TA'
          AND 해촉차월수 = 0    --해촉자 제외
  
        --신인정착 자료 생성
		IF (ISNULL(@TA건수,0) = 0)
		BEGIN
		     --1.자료 생성
		     INSERT 사원_기타관리요소 (사원코드,구분코드,Fact1,Fact5,순서,등록사원코드,등록일자)
		     SELECT 사원코드, 'E00005' AS 구분코드, 'TA' AS Fact1, '자동생성' AS Fact5, 0 AS 순서
			        ,@작업자, GETDATE()
	           FROM #결과 A
              WHERE LEFT(A.위촉일자,6) = @업적년월
				AND A.직책코드 IN ('00025','00027','00032')  --FP대상자(Mentee(00025),일반(00027),독립(00032)) 대상자
			    AND A.신인정착구분 = ''
				AND A.해촉차월수 = 0    --해촉자 제외
			
			--2.기존 자료 신인정착 UPDATE
			UPDATE A
			   SET A.신인정착구분 = 'TA'
	           FROM #결과 A
              WHERE LEFT(A.위촉일자,6) = @업적년월
				AND A.직책코드 IN ('00025','00027','00032')  --FP대상자(Mentee(00025),일반(00027),독립(00032)) 대상자
			    AND A.신인정착구분 = ''
				AND A.해촉차월수 = 0    --해촉자 제외
		END
   END
   ------------------------------------------------------------------------------------//끝	
   /**************************************************************************************************
	                        2.신인정착 TA 자동생성 (끝	)   
   ***************************************************************************************************/	

   /**************************************************************************************************
	                        5.최초멘토사원 자료 추출 (시작)
   ***************************************************************************************************/	
   --1.과거 자료 반영(기존 인트라)
   UPDATE A
      SET A.최초멘토사원코드 = B.멘토사원코드
     FROM #결과 A
	      INNER JOIN 사원_최초멘토사번 B (NOLOCK) ON A.사원코드 = B.사원코드 
                                          AND ISNULL(B.멘토사원코드,'') <> ''

   --2.신전산 자료 반영
   UPDATE A
      SET A.최초멘토사원코드 = B.멘토_사원코드
     FROM #결과 A
	      INNER JOIN 사원_입사신청서 B (NOLOCK) ON A.사원코드 = B.입사자_사원코드 
                                          AND ISNULL(B.멘토_사원코드,'') <> ''
    WHERE ISNULL(최초멘토사원코드,'') = ''
   /**************************************************************************************************
	                        5.최초멘토사원 자료 추출 (끝)   
   ***************************************************************************************************/	
 

   /**************************************************************************************************
	                        10.수수료금액 적립금 자료 추출 (시작)
   --수수료코드 : PB I(MT00002)
   ***************************************************************************************************/	
   --1.Risk적립금 임시 저장
   SELECT 사원코드,
          SUM(CASE WHEN 구분 = 'RISK적립'     THEN 지급액 
  	               WHEN 구분 = 'RISK적립지급' THEN 지급액 * -1
  				   END) AS RISK적립액
     INTO #RISK적립금
     FROM Pay_지급수수료_인명별항목 (NOLOCK) 
    WHERE 지급년월 <= @지급년월
      AND 수수료코드 = 'MT00002'   --DEFAULT VALUE(PB I)
	  AND 보험사코드 = 'ISR112'
	  AND 구분 IN ('Risk적립지급','Risk적립')
    GROUP BY 사원코드

   --2.Risk적립금 반영
   UPDATE A
      SET A.RISK적립액 = ISNULL(B.RISK적립액,0)
     FROM #결과 A
	      INNER JOIN #RISK적립금 B (NOLOCK) ON A.사원코드 = B.사원코드
   
   --3.신인성과적립액/PB적립액 반영
   UPDATE A
      SET A.신인성과적립액 = dbo.UFN_GET_PB1총적립지급총액(A.사원코드,@지급년월,'ISR112','MT00002','신인성과적립')
	     ,A.PB적립액       = dbo.UFN_GET_PB1총적립지급총액(A.사원코드,@지급년월,'ISR112','MT00002','적립')
     FROM #결과 A
   
   DROP TABLE #RISK적립금;
   /**************************************************************************************************
	                        10.수수료금액 적립금 자료 추출 (끝)   
   ***************************************************************************************************/	
      	
   /**************************************************************************************************
	                        11.(SS, SS+) 총수수료 자료 추출(시작)   
   ***************************************************************************************************/	     
	select 사원코드
	       ,SUM(CASE WHEN 수수료코드 = 'HR00004' AND 구분 = '지급' THEN 지급액 ELSE 0 END) AS SS총지급액
		   ,SUM(CASE WHEN 수수료코드 = 'HR00004' AND 구분 = '환수' THEN 지급액 ELSE 0 END) AS SS총환수액
           ,SUM(CASE WHEN 수수료코드 = 'HR00005' AND 구분 = '지급' THEN 지급액 ELSE 0 END) AS SSPLUS총지급액
		   ,SUM(CASE WHEN 수수료코드 = 'HR00005' AND 구분 = '환수' THEN 지급액 ELSE 0 END) AS SSPLUS총환수액
      INTO #사원SS금액
	  FROM Pay_지급수수료_수수료합계 (NOLOCK)
	 WHERE 수수료코드 IN ('HR00004','HR00005')
	 GROUP BY 사원코드

   --2.SS/SS+ 총금액 반영
   UPDATE A
      SET A.SS총지급액     = B.SS총지급액
	     ,A.SS총환수액     = B.SS총환수액
		 ,A.SSPLUS총지급액 = B.SSPLUS총지급액
		 ,A.SSPLUS총환수액 = B.SSPLUS총환수액
     FROM #결과 A
	      INNER JOIN #사원SS금액 B (NOLOCK) ON A.사원코드 = B.사원코드
		     
   DROP TABLE #사원SS금액;
   /**************************************************************************************************
	                        11.(SS, SS+) 총수수료 자료 추출(끝)   
   ***************************************************************************************************/	

   /******************************************************************************************************
                                      20. 조직정보 미매칭 재설정 (시작)
    ******************************************************************************************************/
   --2-1.업적년월 기준  조직 정보 설정
   UPDATE A
      SET A.점포코드 = ISNULL(B.직상점포코드,'')
	     ,A.본부코드 = B.본부
	     ,A.본부명   = B.본부명
		 ,A.지점코드 = B.지점
		 ,A.지점명   = B.지점명
		 ,A.팀코드   = B.팀
		 ,A.팀명     = B.팀명

		 ,A.RM사원코드   = RM.사원코드
		 ,A.EP사원코드   = RM.사원코드
		 ,A.MP사원코드   = MP.사원코드
		 ,A.멘토사원코드 = MT.사원코드
     FROM #결과 A
		  INNER JOIN      사원점포변경이력_시점별V B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
 		  LEFT OUTER JOIN 점포_수수료지사장이력 RM   (NOLOCK) ON B.본부 = RM.점포코드 AND (@업적년월 BETWEEN LEFT(RM.시작년월,6) AND LEFT(RM.종료년월,6))
		  LEFT OUTER JOIN 점포_수수료지사장이력 MP   (NOLOCK) ON B.지점 = MP.점포코드 AND (@업적년월 BETWEEN LEFT(MP.시작년월,6) AND LEFT(MP.종료년월,6)) 
		  LEFT OUTER JOIN 점포_수수료지사장이력 MT   (NOLOCK) ON B.팀   = MT.점포코드 AND (@업적년월 BETWEEN LEFT(MT.시작년월,6) AND LEFT(MT.종료년월,6))
	WHERE A.위촉일자 <> ''
	  AND LEFT(A.위촉일자,6) <= @업적년월

   --2-2.지급년월 기준 위촉자 조직 설정
   UPDATE A
      SET A.점포코드 = ISNULL(B.팀,'')   --mentor이므로 팀코드
	     ,A.본부코드 = B.본부
	     ,A.본부명   = B.본부명
		 ,A.지점코드 = B.지점
		 ,A.지점명   = B.지점명
		 ,A.팀코드   = B.팀
		 ,A.팀명     = B.팀명

		 ,A.RM사원코드   = RM.사원코드
		 ,A.EP사원코드   = RM.사원코드
		 ,A.MP사원코드   = MP.사원코드
		 ,A.멘토사원코드 = MT.사원코드
     FROM #결과 A
		  INNER JOIN 사원점포변경이력_시점별V B    (NOLOCK) ON A.사원코드 = B.사원코드 AND (@지급년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
 		  LEFT OUTER JOIN 점포_수수료지사장이력 RM (NOLOCK) ON B.본부 = RM.점포코드 AND (@지급년월 BETWEEN LEFT(RM.시작년월,6) AND LEFT(RM.종료년월,6))
		  LEFT OUTER JOIN 점포_수수료지사장이력 MP (NOLOCK) ON B.지점 = MP.점포코드 AND (@지급년월 BETWEEN LEFT(MP.시작년월,6) AND LEFT(MP.종료년월,6)) 
		  LEFT OUTER JOIN 점포_수수료지사장이력 MT (NOLOCK) ON B.팀   = MT.점포코드 AND (@지급년월 BETWEEN LEFT(MT.시작년월,6) AND LEFT(MT.종료년월,6))
   	WHERE A.위촉일자 <> ''
	  AND LEFT(A.위촉일자,6) = @지급년월
	  AND ISNULL(A.본부코드,'') = ''
   /******************************************************************************************************
                                      20. 조직정보 미매칭 재설정 (끝)
    ******************************************************************************************************/
	 
   /******************************************************************************************************
                                      30. 성적 설정 (시작)
    ******************************************************************************************************/
   --1.조회년월 ~ 14차월까지 자료 임시저장
   SELECT A.산출년월, A.사원코드
         ,(DATEDIFF(MONTH, A.산출년월+'01', @업적년월+'01' )+1) AS 회차
		 ,SUM(CASE WHEN A.보험사코드 = 'ISR112'  THEN A.MC ELSE 0 END) AS MC
		 ,SUM(CASE WHEN A.보험사코드 <> 'ISR112' THEN A.MC ELSE 0 END) AS 신인C
		 ,SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN A.성적이월NMC ELSE 0 END) AS 성적이월없는NMC
		 ,SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN A.NMC ELSE 0 END) AS 전월미환수NMC
		 ,SUM(CASE WHEN A.보험사코드 <> 'ISR112' THEN A.성적이월NMC ELSE 0 END) AS 신인NC
		 ,SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN A.본인계약NMC ELSE 0 END) AS 본인계약NMC
    INTO #임시성적
    FROM 계약_유지율_보험사별 A (NOLOCK) 
         INNER JOIN SY_HRCODE B ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
   WHERE A.산출년월 BETWEEN @14회차업적년월 AND @업적년월
     --AND A.사원코드 = '000729'
   GROUP BY A.산출년월, A.사원코드,(DATEDIFF(month, A.산출년월+'01',@업적년월+'01' )+1)

   --2.NMC13회차 설정
   UPDATE A
      SET A.NMC13회차 = B.전월미환수NMC
     FROM #결과 A
          INNER JOIN #임시성적 B ON A.사원코드 = B.사원코드
    WHERE B.회차 = 13

   --3.회차별 저장
   SELECT 사원코드
          ,SUM(CASE WHEN 회차 = 1  THEN MC ELSE 0 END) AS MC_01
		  ,SUM(CASE WHEN 회차 = 2  THEN MC ELSE 0 END) AS MC_02
		  ,SUM(CASE WHEN 회차 = 3  THEN MC ELSE 0 END) AS MC_03
		  ,SUM(CASE WHEN 회차 = 4  THEN MC ELSE 0 END) AS MC_04
		  ,SUM(CASE WHEN 회차 = 5  THEN MC ELSE 0 END) AS MC_05
		  ,SUM(CASE WHEN 회차 = 6  THEN MC ELSE 0 END) AS MC_06
		  ,SUM(CASE WHEN 회차 = 7  THEN MC ELSE 0 END) AS MC_07
		  ,SUM(CASE WHEN 회차 = 8  THEN MC ELSE 0 END) AS MC_08
		  ,SUM(CASE WHEN 회차 = 9  THEN MC ELSE 0 END) AS MC_09
		  ,SUM(CASE WHEN 회차 = 10 THEN MC ELSE 0 END) AS MC_10
		  ,SUM(CASE WHEN 회차 = 11 THEN MC ELSE 0 END) AS MC_11
		  ,SUM(CASE WHEN 회차 = 12 THEN MC ELSE 0 END) AS MC_12
		  ,SUM(CASE WHEN 회차 = 13 THEN MC ELSE 0 END) AS MC_13
		  ,SUM(CASE WHEN 회차 = 14 THEN MC ELSE 0 END) AS MC_14

          ,SUM(CASE WHEN 회차 = 1  THEN 신인C ELSE 0 END) AS 신인C_01
		  ,SUM(CASE WHEN 회차 = 2  THEN 신인C ELSE 0 END) AS 신인C_02
		  ,SUM(CASE WHEN 회차 = 3  THEN 신인C ELSE 0 END) AS 신인C_03
		  ,SUM(CASE WHEN 회차 = 4  THEN 신인C ELSE 0 END) AS 신인C_04
		  ,SUM(CASE WHEN 회차 = 5  THEN 신인C ELSE 0 END) AS 신인C_05
		  ,SUM(CASE WHEN 회차 = 6  THEN 신인C ELSE 0 END) AS 신인C_06
		  ,SUM(CASE WHEN 회차 = 7  THEN 신인C ELSE 0 END) AS 신인C_07
		  ,SUM(CASE WHEN 회차 = 8  THEN 신인C ELSE 0 END) AS 신인C_08
		  ,SUM(CASE WHEN 회차 = 9  THEN 신인C ELSE 0 END) AS 신인C_09
		  ,SUM(CASE WHEN 회차 = 10 THEN 신인C ELSE 0 END) AS 신인C_10
		  ,SUM(CASE WHEN 회차 = 11 THEN 신인C ELSE 0 END) AS 신인C_11
		  ,SUM(CASE WHEN 회차 = 12 THEN 신인C ELSE 0 END) AS 신인C_12
		  ,SUM(CASE WHEN 회차 = 13 THEN 신인C ELSE 0 END) AS 신인C_13
		  ,SUM(CASE WHEN 회차 = 14 THEN 신인C ELSE 0 END) AS 신인C_14

          ,SUM(CASE WHEN 회차 = 1  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_01
		  ,SUM(CASE WHEN 회차 = 2  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_02
		  ,SUM(CASE WHEN 회차 = 3  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_03
		  ,SUM(CASE WHEN 회차 = 4  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_04
		  ,SUM(CASE WHEN 회차 = 5  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_05
		  ,SUM(CASE WHEN 회차 = 6  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_06
		  ,SUM(CASE WHEN 회차 = 7  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_07
		  ,SUM(CASE WHEN 회차 = 8  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_08
		  ,SUM(CASE WHEN 회차 = 9  THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_09
		  ,SUM(CASE WHEN 회차 = 10 THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_10
		  ,SUM(CASE WHEN 회차 = 11 THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_11
		  ,SUM(CASE WHEN 회차 = 12 THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_12
		  ,SUM(CASE WHEN 회차 = 13 THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_13
		  ,SUM(CASE WHEN 회차 = 14 THEN 성적이월없는NMC ELSE 0 END) AS 성적이월없는NMC_14

          ,SUM(CASE WHEN 회차 = 1  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_01
		  ,SUM(CASE WHEN 회차 = 2  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_02
		  ,SUM(CASE WHEN 회차 = 3  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_03
		  ,SUM(CASE WHEN 회차 = 4  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_04
		  ,SUM(CASE WHEN 회차 = 5  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_05
		  ,SUM(CASE WHEN 회차 = 6  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_06
		  ,SUM(CASE WHEN 회차 = 7  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_07
		  ,SUM(CASE WHEN 회차 = 8  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_08
		  ,SUM(CASE WHEN 회차 = 9  THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_09
		  ,SUM(CASE WHEN 회차 = 10 THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_10
		  ,SUM(CASE WHEN 회차 = 11 THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_11
		  ,SUM(CASE WHEN 회차 = 12 THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_12
		  ,SUM(CASE WHEN 회차 = 13 THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_13
		  ,SUM(CASE WHEN 회차 = 14 THEN 전월미환수NMC ELSE 0 END) AS 전월미환수NMC_14

          ,SUM(CASE WHEN 회차 = 1  THEN 신인NC ELSE 0 END) AS 신인NC_01
		  ,SUM(CASE WHEN 회차 = 2  THEN 신인NC ELSE 0 END) AS 신인NC_02
		  ,SUM(CASE WHEN 회차 = 3  THEN 신인NC ELSE 0 END) AS 신인NC_03
		  ,SUM(CASE WHEN 회차 = 4  THEN 신인NC ELSE 0 END) AS 신인NC_04
		  ,SUM(CASE WHEN 회차 = 5  THEN 신인NC ELSE 0 END) AS 신인NC_05
		  ,SUM(CASE WHEN 회차 = 6  THEN 신인NC ELSE 0 END) AS 신인NC_06
		  ,SUM(CASE WHEN 회차 = 7  THEN 신인NC ELSE 0 END) AS 신인NC_07
		  ,SUM(CASE WHEN 회차 = 8  THEN 신인NC ELSE 0 END) AS 신인NC_08
		  ,SUM(CASE WHEN 회차 = 9  THEN 신인NC ELSE 0 END) AS 신인NC_09
		  ,SUM(CASE WHEN 회차 = 10 THEN 신인NC ELSE 0 END) AS 신인NC_10
		  ,SUM(CASE WHEN 회차 = 11 THEN 신인NC ELSE 0 END) AS 신인NC_11
		  ,SUM(CASE WHEN 회차 = 12 THEN 신인NC ELSE 0 END) AS 신인NC_12
		  ,SUM(CASE WHEN 회차 = 13 THEN 신인NC ELSE 0 END) AS 신인NC_13
		  ,SUM(CASE WHEN 회차 = 14 THEN 신인NC ELSE 0 END) AS 신인NC_14

          ,SUM(CASE WHEN 회차 = 1  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_01
		  ,SUM(CASE WHEN 회차 = 2  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_02
		  ,SUM(CASE WHEN 회차 = 3  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_03
		  ,SUM(CASE WHEN 회차 = 4  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_04
		  ,SUM(CASE WHEN 회차 = 5  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_05
		  ,SUM(CASE WHEN 회차 = 6  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_06
		  ,SUM(CASE WHEN 회차 = 7  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_07
		  ,SUM(CASE WHEN 회차 = 8  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_08
		  ,SUM(CASE WHEN 회차 = 9  THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_09
		  ,SUM(CASE WHEN 회차 = 10 THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_10
		  ,SUM(CASE WHEN 회차 = 11 THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_11
		  ,SUM(CASE WHEN 회차 = 12 THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_12
		  ,SUM(CASE WHEN 회차 = 13 THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_13
		  ,SUM(CASE WHEN 회차 = 14 THEN 본인계약NMC ELSE 0 END) AS 본인계약NMC_14
     INTO #사원별성적
     FROM #임시성적
	 GROUP BY 사원코드

   DROP TABLE #임시성적;
   /******************************************************************************************************
                                      30. 성적 설정 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      90.결과 조회 (시작)
    ******************************************************************************************************/

       --[교육수당/정착지원수수료]시 위촉일자 정렬
        SELECT A.지급년월
		       ,SS01.사용인코드 AS 메트코드
               ,A.사원코드, B.사원명
			   ,A.직책코드, E.권한명 AS 직책명

			   ,A.재직구분, SY01.NM_CODE AS 재직구분명,A.재직상세

		       ,A.위촉일자, A.위촉차월수, A.해촉일자, A.해촉차월수
			   ,A.도입자사원코드 AS 추천인코드, S01.사원명 AS 추천인명
			   
			   ,(CASE WHEN A.자격정지코드 = '' THEN ''
			          ELSE ISNULL(SY02.NM_CODE,'')+'('+A.자격정지+')'
					  END) AS 자격정지
               ,A.입과여부
			   ,A.본부코드, A.본부명, A.지점코드, A.지점명  --, A.팀코드, A.팀명
			   
			   ,SS02.사용인코드 AS 멘토메트코드,A.멘토사원코드, S02.사원명 AS 멘토사원명
			   
		       ,A.최초멘토사원코드, S03.사원명 AS 최초멘토사원명
		       ,A.SSPLUS대상자
			   ,A.SS총지급액,A.SS총환수액,A.SSPLUS총지급액,A.SSPLUS총환수액
			   ,A.SS지급액,A.AA지급액,A.전년도소득
			   ,A.PB적립액,A.신인성과적립액,A.RISK적립액
			   ,A.신인정착구분, (SY03.NM_CODE) AS 신인정착구분명
		       --A.직급코드, D.NM_CODE AS 직급명 
			      
			   --,A.유지MC13회차,A.NMC13회차  --해당 항목 사용하지 않음

			   --성적
			   ,MC_01,MC_02,MC_03,MC_04,MC_05,MC_06,MC_07,MC_08,MC_09,MC_10,MC_11,MC_12,MC_13,MC_14
			   ,성적이월없는NMC_01,성적이월없는NMC_02,성적이월없는NMC_03,성적이월없는NMC_04,성적이월없는NMC_05,성적이월없는NMC_06,성적이월없는NMC_07,성적이월없는NMC_08,성적이월없는NMC_09,성적이월없는NMC_10,성적이월없는NMC_11,성적이월없는NMC_12,성적이월없는NMC_13,성적이월없는NMC_14
			   ,전월미환수NMC_01,전월미환수NMC_02,전월미환수NMC_03,전월미환수NMC_04,전월미환수NMC_05,전월미환수NMC_06,전월미환수NMC_07,전월미환수NMC_08,전월미환수NMC_09,전월미환수NMC_10,전월미환수NMC_11,전월미환수NMC_12,전월미환수NMC_13,전월미환수NMC_14
			   ,본인계약NMC_01,본인계약NMC_02,본인계약NMC_03,본인계약NMC_04,본인계약NMC_05,본인계약NMC_06,본인계약NMC_07,본인계약NMC_08,본인계약NMC_09,본인계약NMC_10,본인계약NMC_11,본인계약NMC_12,본인계약NMC_13,본인계약NMC_14

			   ,신인C_01,신인C_02,신인C_03,신인C_04,신인C_05,신인C_06,신인C_07,신인C_08,신인C_09,신인C_10,신인C_11,신인C_12,신인C_13,신인C_14
		       ,신인NC_01,신인NC_02,신인NC_03,신인NC_04,신인NC_05,신인NC_06,신인NC_07,신인NC_08,신인NC_09,신인NC_10,신인NC_11,신인NC_12,신인NC_13,신인NC_14
			   
          FROM #결과 A
	           LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
	      	   
	      	  --LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
	      	   LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드

			   LEFT OUTER JOIN 사원마스터 S01 (NOLOCK)  ON A.도입자사원코드   = S01.사원코드
			   LEFT OUTER JOIN 사원마스터 S02 (NOLOCK)  ON A.멘토사원코드     = S02.사원코드
			   LEFT OUTER JOIN 사원마스터 S03 (NOLOCK)  ON A.최초멘토사원코드 = S03.사원코드

			   LEFT OUTER JOIN SY_HRCODE SY01 (NOLOCK) ON A.재직구분     = SY01.CD_CODE AND SY01.CL_CODE = 'HU202'
			   LEFT OUTER JOIN SY_HRCODE SY02 (NOLOCK) ON A.자격정지코드 = SY02.CD_CODE AND SY02.CL_CODE = 'HU245'  --자격정지
			   LEFT OUTER JOIN SY_HRCODE SY03 (NOLOCK) ON A.신인정착구분 = SY03.CD_CODE AND SY03.CL_CODE = 'HU246'  --신인정착

			   LEFT OUTER JOIN 사원_사용인코드 SS01 (NOLOCK) ON A.사원코드     = SS01.사원코드 AND SS01.보험사코드 = 'ISR112'
			   LEFT OUTER JOIN 사원_사용인코드 SS02 (NOLOCK) ON A.멘토사원코드 = SS02.사원코드 AND SS02.보험사코드 = 'ISR112'

			   LEFT OUTER JOIN #사원별성적 SV ON A.사원코드 = SV.사원코드
         ORDER BY A.사원코드
   /******************************************************************************************************
                                      90.결과 조회 (끝)
    ******************************************************************************************************/
END

