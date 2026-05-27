
/*********************************************************************
-- 설명		:	지급수수료 정산 현황조회.
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H

-- 마감정보 테이블 :  select * from SY_마감관리_지사수수료_정산마감

-- EXEC P_지급수수료계산_MFS통합_조회 '201905','20','ALL','','ADMIN'
**********************************************************************/
CREATE PROC [dbo].[P_지급수수료계산_MFS통합_조회]
  @지급년월         VARCHAR(6)  = '',  
  @수수료집계구분   VARCHAR(2)  = '',    --인사수수료(10)/메트라이프수수료(20)/타생(손)보수수료(30),총지급수수료계산(99)
  @수수료코드	    VARCHAR(10) = '',    --ALL,Commission, PB I,..
  @보험사코드	    VARCHAR(10) = '',
  @작업자	        VARCHAR(10)	= ''  
AS
  SET NOCOUNT ON;
   
  DECLARE @업적년월 VARCHAR(6) = '';

CREATE TABLE #결과(
  업적년월        VARCHAR(6)
 ,지급년월        VARCHAR(6)
 ,수수료코드      VARCHAR(10)
 ,하위수수료코드  VARCHAR(10)
 ,마감구분        VARCHAR(10)
 ,수수료분류      VARCHAR(50)
 ,수수료명        VARCHAR(50)
 ,하위수수료명    VARCHAR(50)
 ,건별마감        VARCHAR(1)
 ,건별마감_비고   VARCHAR(200)
 ,수수료정산      VARCHAR(1)
 ,정렬순서        INT DEFAULT 0
 ,정렬순서2       INT DEFAULT 0
 ,건수            NUMERIC(10,0) DEFAULT 0
 ,지급액          NUMERIC(18,0) DEFAULT 0
 ,수수료정산기준  VARCHAR(1) DEFAULT 'F'
 )

BEGIN  
     SET @업적년월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,@지급년월+'01'),112);
	 
     --1.마감년월에 자료가 없으면 기본값 저장
     IF NOT EXISTS(SELECT 'X' FROM SY_마감관리_지사수수료_정산마감 WHERE 지급년월 = @지급년월 AND 마감구분 = '지급') 
	 BEGIN
	      --지급년월 <= 2019.05월 이전자료는 기본값으로 마감처리함.
          INSERT INTO SY_마감관리_지사수수료_정산마감(업적년월,지급년월,보험사코드,마감구분,건별마감,수수료정산,수수료정산_지사오픈,등록사원코드,등록일자,수정사원코드,수정일자)
	      SELECT @업적년월
		        ,@지급년월
				,CD_CODE     --마감항목코드
				,'지급'
				,(CASE WHEN @지급년월 <= '201905' THEN 'B' ELSE 'A' END) AS 건별마감
				,(CASE WHEN @지급년월 <= '201905' THEN 'T' ELSE 'F' END) AS 수수료정산_지사오픈
				,(CASE WHEN @지급년월 <= '201905' THEN 'T' ELSE 'F' END) AS 수수료정산
		        ,@작업자
				,GETDATE()
				,@작업자
				,GETDATE() 
		   FROM SY_HRCODE 
		  WHERE CL_CODE = 'IS900' 
		    AND CD_CODE <> '*' 
			AND LTRIM(RTRIM(STR_RELATION6)) = 'T'  --지급수수료계산/마감항목(중분류)
     END
       
	   
     --2.수수료금액 조회
	 -----------------------------------------------------------------------//시작
	 --2-1.수수료금액 저장
	 -- 작업구분(=수입일반) : 일반 타(생/손)보 수수료
     SELECT 수수료코드, COUNT(*) 건수, ISNULL(SUM(지급액),0) 지급액
	   INTO #수수료합계
       FROM Pay_지급수수료_수수료합계 (NOLOCK)			
      WHERE 지급년월 = @지급년월 
	    --AND (CASE WHEN @지급년월 <= '201905' THEN '1' ELSE ISNULL(작업구분,'') END)
		--  = (CASE WHEN @지급년월 <= '201905' THEN '1' ELSE '자동'              END)
		AND ISNULL(작업구분,'') IN ('','자동','수입일반')
		AND 수수료코드 LIKE (CASE WHEN @수수료집계구분 = '10' THEN 'HR%' ELSE 'MT%' END)  --10:인사수수료, 20:메트+타생(손보) 지급수수료
      GROUP BY 수수료코드
	 
	 --2-2.수수료없는 수수료코드 저장
	 INSERT #수수료합계(수수료코드,건수,지급액)
     SELECT A.CD_CODE AS 수수료코드, 0 AS 건수, 0 AS지급액
	   FROM SY_HRCODE A (NOLOCK)
	        LEFT OUTER JOIN #수수료합계 B ON A.CD_CODE = B.수수료코드
      WHERE A.CL_CODE = 'IS900'
	    AND A.CD_CODE <> '*' 
		AND A.CD_CODE LIKE (CASE WHEN @수수료집계구분 = '10' THEN 'HR%' ELSE 'MT%' END)  --10:인사수수료, 20:메트+타생(손보) 지급수수료
		AND B.수수료코드 IS NULL
	 -----------------------------------------------------------------------//끝
	  
	 --3.마감년월 자료 조회
	 ------------------------------------------------------------------------------//시작
	 --3-0.수수료코드 매칭 자료 저장
	 INSERT #결과(업적년월,지급년월,수수료코드,하위수수료코드,마감구분,수수료분류,수수료명,건별마감,건별마감_비고,수수료정산,정렬순서,정렬순서2,건수,지급액,수수료정산기준)
     SELECT  A.업적년월
	        ,A.지급년월
	        ,A.보험사코드 AS 수수료코드
			,A.보험사코드 AS 하위수수료코드
			,A.마감구분
			,LTRIM(RTRIM(B.STR_RELATION2)) AS 수수료분류
	        ,(CASE WHEN (LTRIM(RTRIM(B.STR_RELATION7)) <> '') THEN LTRIM(RTRIM(B.STR_RELATION7)) ELSE B.NM_CODE END) AS 수수료명
			,A.건별마감
			,A.건별마감_비고
			,A.수수료정산
			,B.NO_SORT AS 정렬순서
			,0         AS 정렬순서2
			,C.건수
			,C.지급액
			,'T' AS 수수료정산기준
	   FROM SY_마감관리_지사수수료_정산마감 A
	        LEFT OUTER JOIN SY_HRCODE B  (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS900' AND LTRIM(RTRIM(B.STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
			LEFT OUTER JOIN #수수료합계 C         ON A.보험사코드 = C.수수료코드
	  WHERE A.지급년월 = @지급년월 
	    AND A.마감구분 = '지급'  
		AND A.보험사코드 LIKE (CASE WHEN @수수료집계구분 = '10' THEN 'HR%' ELSE 'MT%' END)  --10:인사수수료, 20:메트+타생(손보) 지급수수료

     --10:인사수수료
	 --3-1.수수료(동시) 포함되어서 작업되는 수수료 저장 
     --  Special Subsidy (Plus 포함) : Special Subsidy (HR00004), Special Subsidy Plus(HR00005)     
	 --3-1.수수료(동시) 포함되어서 작업되는 수수료 저장 
     --  본부장IP(활동비 포함) : 본부장IP(HR00007), 본부장 활동비(HR00008)
         
     IF @수수료집계구분 = '20'  --20:메트+타생(손보) 지급수수료
	 BEGIN
          --3-2.수수료(동시) 포함되어서 작업되는 수수료 저장 
          --  Mentor 자격(조직육성AA 포함) : Mentor자격수당 (MT00004), Mentor조직육성AA수당 (MT00006)
          INSERT #결과(업적년월,지급년월,수수료코드,하위수수료코드,마감구분,수수료분류,수수료명,하위수수료명,건별마감,건별마감_비고,수수료정산,정렬순서,정렬순서2,건수,지급액)
          SELECT  A.업적년월
                 ,A.지급년월
                 ,A.수수료코드
          		,C.수수료코드 AS 하위수수료코드
          		,A.마감구분
          		,A.수수료분류
          		,A.수수료명
                 ,LTRIM(RTRIM(B.NM_CODE)) AS 하위수수료명
          		,A.건별마감
          		,A.건별마감_비고
          		,A.수수료정산
          		,A.정렬순서
          		,1         AS 정렬순서2
          		,C.건수
          		,C.지급액
            FROM #수수료합계 C
          		LEFT OUTER JOIN #결과 A               ON A.수수료코드= 'MT00004'
          		LEFT OUTER JOIN SY_HRCODE B  (NOLOCK) ON C.수수료코드 = B.CD_CODE AND B.CL_CODE = 'IS900' --AND LTRIM(RTRIM(B.STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
           WHERE C.수수료코드 = 'MT00006'
	
          --3-3.수수료(동시) 포함되어서 작업되는 수수료 저장 
          --  Spin-off 일시금(보너스 포함) : Spin-off Bonus (MT00016), Spin-off 일시금(MT00015)
          INSERT #결과(업적년월,지급년월,수수료코드,하위수수료코드,마감구분,수수료분류,수수료명,하위수수료명,건별마감,건별마감_비고,수수료정산,정렬순서,정렬순서2,건수,지급액)
          SELECT  A.업적년월
                 ,A.지급년월
                 ,A.수수료코드
          		,C.수수료코드 AS 하위수수료코드
          		,A.마감구분
          		,A.수수료분류
          		,A.수수료명
                 ,LTRIM(RTRIM(B.NM_CODE)) AS 하위수수료명
          		,A.건별마감
          		,A.건별마감_비고
          		,A.수수료정산
          		,A.정렬순서
          		,1         AS 정렬순서2
          		,C.건수
          		,C.지급액
            FROM #수수료합계 C
          		LEFT OUTER JOIN #결과 A               ON A.수수료코드= 'MT00015'
          		LEFT OUTER JOIN SY_HRCODE B  (NOLOCK) ON C.수수료코드 = B.CD_CODE AND B.CL_CODE = 'IS900' --AND LTRIM(RTRIM(B.STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
           WHERE C.수수료코드 = 'MT00016'

         --3-4.수수료(동시) 포함되어서 작업되는 수수료 저장 
         --  타생(손)보 일반(MP오버라이드 포함) : 타생(손)보 : 일반수수료(MT00090) + MP오버라이드(생보)(MT00010) + MP오버라이드(손보)(MT00011)
         INSERT #결과(업적년월,지급년월,수수료코드,하위수수료코드,마감구분,수수료분류,수수료명,하위수수료명,건별마감,건별마감_비고,수수료정산,정렬순서,정렬순서2,건수,지급액)
         SELECT  A.업적년월
                ,A.지급년월
                ,A.수수료코드
         		,C.수수료코드 AS 하위수수료코드
         		,A.마감구분
         		,A.수수료분류
         		,A.수수료명
                ,LTRIM(RTRIM(B.NM_CODE)) AS 하위수수료명
         		,A.건별마감
         		,A.건별마감_비고
         		,A.수수료정산
         		,A.정렬순서
         		,1         AS 정렬순서2
         		,C.건수
         		,C.지급액
           FROM #수수료합계 C
         		LEFT OUTER JOIN #결과 A               ON A.수수료코드 = 'MT00090'
         		LEFT OUTER JOIN SY_HRCODE B  (NOLOCK) ON C.수수료코드 = B.CD_CODE AND B.CL_CODE = 'IS900' --AND LTRIM(RTRIM(B.STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
          WHERE C.수수료코드 IN ('MT00010','MT00011')

         --3-5.수수료(동시) 포함되어서 작업되는 수수료 저장 
         --  CM Initial Payment (MT00019) : 타생(손)보 : CMACTINGBONUS (MT00021) + CM OVERRIDE (MT00022) + CM최저활동비 (MT00020)
		 -- CM 수수료 개발되면 주석 제외
		 /*
         INSERT #결과(업적년월,지급년월,수수료코드,하위수수료코드,마감구분,수수료분류,수수료명,하위수수료명,건별마감,건별마감_비고,수수료정산,정렬순서,정렬순서2,건수,지급액)
         SELECT  A.업적년월
                ,A.지급년월
                ,A.수수료코드
         		,C.수수료코드 AS 하위수수료코드
         		,A.마감구분
         		,A.수수료분류
         		,A.수수료명
                ,LTRIM(RTRIM(B.NM_CODE)) AS 하위수수료명
         		,A.건별마감
         		,A.건별마감_비고
         		,A.수수료정산
         		,A.정렬순서
         		,1         AS 정렬순서2
         		,C.건수
         		,C.지급액
           FROM #수수료합계 C
         		LEFT OUTER JOIN #결과 A               ON A.수수료코드 = 'MT00019'
         		LEFT OUTER JOIN SY_HRCODE B  (NOLOCK) ON C.수수료코드 = B.CD_CODE AND B.CL_CODE = 'IS900' --AND LTRIM(RTRIM(B.STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
          WHERE C.수수료코드 IN ('MT00021','MT00022','MT00020')
		  */
	 END
	 ------------------------------------------------------------------------------//끝
	 
	 --4.메트라이프(증권번호별수수료내역) 이관내역 조회
	 ------------------------------------------------------------------------------//시작
	 IF @지급년월 >= '201906'
	 BEGIN
         INSERT #결과(업적년월,지급년월,수수료코드,하위수수료코드,마감구분,수수료분류,수수료명,하위수수료명,건별마감,건별마감_비고,수수료정산,정렬순서,정렬순서2,건수,지급액)
         SELECT  @업적년월  AS 업적년월
                ,@지급년월  AS 지급년월
                ,'0000000'  AS수수료코드
         		,'0000000'  AS 하위수수료코드
         		,'지급'     AS 마감구분
         		,'이관반영' AS 수수료분류
         		,'[커미션계산] 이관반영' AS 수수료명
                ,'이관일자 : '+CONVERT(VARCHAR(50),DATEADD(D,0,MAX(등록일자)),120)  AS 하위수수료명
         		,'B'  AS 건별마감
         		,'T'  AS 건별마감_비고
         		,'T'  AS 수수료정산
         		,0    AS 정렬순서
         		,0    AS 정렬순서2
         		,COUNT(*) AS 건수				
         		,0        AS 지급액 --,SUM(FSR산출커미션) AS 지급액
           FROM MLK_증권번호별수수료내역
          WHERE 마감년월 = @업적년월
	 END
	 ------------------------------------------------------------------------------//끝

    --9.최종 결과조회
	SELECT 업적년월,지급년월,수수료코드,하위수수료코드,마감구분,수수료분류,수수료명,하위수수료명
	      ,건별마감,건별마감_비고,수수료정산,정렬순서,정렬순서2,건수,지급액,수수료정산기준
	  FROM #결과
	 ORDER BY 정렬순서, 정렬순서2

    DROP TABLE #수수료합계;
END
