

/***************************************************************
-- 작성일	:	2019.08.19
-- 작성자	:	B.S.H
-- 설명		:	타생(손)보 일반수수료 건별조회 (FPIncomeResultListPgm.xfdl 화면 사용) 

-- 변경이력	: 
-- 참고사항	: 

-- 신 PROC : EXEC  dbo.P_지급수수료_타생손보일반수수료조회 '201908','0000000001','N','ISR207',-9999,9999,'19000101','20190731','','201705','201705','','01','ADMIN','00',''

-- Drop Proc P_지급수수료_타생손보일반수수료조회
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_타생손보일반수수료조회]  
 @지급년월		AS VARCHAR(6),	
 @점포코드   	AS VARCHAR(10),  --조회하고자 하는 조직코드
 @보험사구분    AS VARCHAR(10),  --전체(C)/생보(L)/손보(N)
 @보험사코드	AS VARCHAR(10),  --생손보전체(ISR000),생보전체(ISR100),손보전체(ISR200) OR 보험사코드
 @시작회차		AS INT,			 --20171122 회차검색조건변경 
 @종료회차		AS INT,
 @계약시작일자	AS VARCHAR(8),
 @계약종료일자	AS VARCHAR(8),
 @증권번호  	AS VARCHAR(20),
 @조회시작년월	AS VARCHAR(6),
 @조회종료년월	AS VARCHAR(6),
 @계약상태	    AS VARCHAR(100) = '',  --사용하지 않음
 @조회구분	    AS VARCHAR(10),        --01:조회, 02:구간조회(원수사코드 OR 증권번호 필요) -> 증권번호 조회시 조직 필요 없음.
 @작업자		AS VARCHAR(10),
 @권한			AS VARCHAR(10),
 @FP사원		AS VARCHAR(20)
AS  
SET NOCOUNT ON;

DECLARE 
       @점포레벨	      AS NVARCHAR(10) = '0'
       ,@수수료마감체크   AS INT = 0
	   ,@업적년월         AS VARCHAR(6) = ''
	   ,@업적년월말일자   AS VARCHAR(8) = '' ;

BEGIN  
 
   --점포레벨 조회
   --SELECT @점포레벨 = 점포레벨 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = @점포코드;
      
   SET @FP사원 = isnull(@FP사원,'');
   
   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월       = LEFT(@업적년월말일자,6);
   
   /******************************************************************************************************
                                      1. 보험사 선택 (시작)    
    ******************************************************************************************************/
   --1.검색조건 원수사조회
   IF @보험사코드 = 'ISR000' SET @보험사구분 = 'C';

   SELECT CD_CODE, NM_CODE, NM_REMARK, NO_SORT, STR_RELATION1, STR_RELATION2
     INTO #보험사코드
     FROM SY_HRCODE 
    WHERE CL_CODE = 'IS01' 
	  AND YN_USE = 'T' 
	  AND CD_CODE <> '*'	
	  AND   CASE WHEN @보험사구분 = 'C' THEN '1' ELSE STR_RELATION2 END  --원수사구분(전체(C)/생보(L)/손보(N))
		 =	CASE WHEN @보험사구분 = 'C' THEN '1' ELSE @보험사구분   END
	  AND   CASE WHEN (@보험사코드 = 'ISR000' OR @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200') THEN '1' ELSE CD_CODE     END  --원수사 선택
		 =	CASE WHEN (@보험사코드 = 'ISR000' OR @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200') THEN '1' ELSE @보험사코드 END

   CREATE CLUSTERED INDEX IS_IDX ON #보험사코드(CD_CODE);
   /******************************************************************************************************
                                      1. 보험사 선택 (끝)    
    ******************************************************************************************************/

   /******************************************************************************************************
                                      2. 마감체크 (시작)    
    ******************************************************************************************************/
   /*
   --	마감체크
   SELECT @수수료마감체크 = count(수수료정산)
   from SY_마감관리_지사수수료_정산마감 (NOLOCK)
   where 지급년월 = @지급년월
   and 마감구분 = '지급'
   and 보험사코드 IN (select CD_CODE from #보험사코드)

   IF ( @수수료마감체크 = 0 )
   BEGIN
		Raiserror('해당월 데이터가 없습니다.',16, 1, '', '', '')
		return;
   END

   IF ( @권한 <> '00' ) --본사제외
   BEGIN
	   IF EXISTS (SELECT 'x' from SY_마감관리_지사수수료_정산마감 (NOLOCK)   
					  where 지급년월 = @지급년월   
					  and 보험사코드 IN (select CD_CODE from #보험사코드)   
					  and 수수료정산 = 'F')
	   BEGIN
			Raiserror('본사마감후 조회가 가능합니다.',16, 1, '', '', '')
			return;
	   END
	END
	*/
   /******************************************************************************************************
                                      2. 마감체크 (끝)
    ******************************************************************************************************/
   

   /******************************************************************************************************
                                      3. 결과 조회 (시작)    
    ******************************************************************************************************/
   --2.결과조회
   IF @조회구분 = '01'  --조회 (증권번호 및 조회시작년월, 조회종료년월 사용하지 않음)
   BEGIN
   --PRINT getdate()
	  IF @점포코드 = '0000000001'  --회사전체 조회
	  BEGIN
		IF ISNULL(@계약시작일자,'19000101') = '19000101'
		BEGIN
		     --대상조회
			 SELECT A.지급년월, A.보험사코드, A.사원코드, A.위촉일자, A.해촉일자, A.해촉대상자
                    ,(CASE WHEN A.해촉대상자 = 'Y' THEN dbo.UFN_GET_해촉차월수(A.사원코드, A.지급년월+'01') ELSE 0 END) AS 해촉차월수
		            ,A.지급대상자, A.분할지급건대상자, A.분급지급여부
                    ,A.분급대상자, A.지점장분급대상자, A.갱신거부자
                    ,A.증권번호, A.수수료명, A.계약일자, A.납입회차, A.총지급회차
                    ,A.분급회차
                    ,(CASE WHEN A.분급회차 = 12 THEN '분급' ELSE '' END) AS 분급여부
		            ,A.공유율
		            ,(CASE WHEN ISNULL(A.계약이관구분,'') = '01' THEN '이관' ELSE '' END) AS 계약이관여부
		            ,A.보험사지급액, A.FP기준금액, A.실지급액, ROUND(A.지급액,0,1) AS 지급액
					,(CASE WHEN A.지급대상자 = 'N' AND A.지급액 > 0 THEN 0 ELSE ROUND(A.지급액,0,1) END) AS 최종지급액
		            ,CONVERT(NUMERIC(18,0),ROUND(A.적립액,0,1)) AS 적립액
		            ,A.지점장사원코드		
		            ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR지급액,0,1)) AS MPOVR지급액
		            ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR적립액,0,1)) AS MPOVR적립액
		            ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR기준금액,0,1)) AS MPOVR기준금액
		            ,(A.MPOVR기준지급율 * 100) AS MPOVR기준지급율
		            ,(A.MPOVR지급율 * 100) AS MPOVR지급율
		            ,(A.MPOVR적립율 * 100) AS MPOVR적립율
					,A.증번ID
					,A.지점코드,A.팀코드
				    ,B.점포명, B.본부, B.본부명, B.지사, B.지사명, B.지점명, B.팀명
				    ,C.NM_CODE AS 보험사명
				    ,S.사원명
               INTO #임시
			   FROM Pay_지급수수료_타생손보_일반_이력 A (NOLOCK)
			        INNER JOIN F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드
			        INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
			        INNER JOIN 사원마스터  S (NOLOCK) ON A.사원코드 = S.사원코드
			  WHERE A.지급년월 = @지급년월
			    AND A.증권번호 LIKE @증권번호+'%'					  
			    AND  (CASE WHEN @FP사원 = '' THEN '1' ELSE A.사원코드 END)
			       = (CASE WHEN @FP사원 = '' THEN '1' ELSE @FP사원 END)
     		    AND A.납입회차 BETWEEN @시작회차 AND @종료회차
			    --AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
			    AND (CASE WHEN ISNULL(A.계약일자,'') = '' THEN @계약시작일자 
				          ELSE (CASE WHEN A.계약일자 = '' THEN @계약시작일자 ELSE A.계약일자 END) 
						  END)  BETWEEN @계약시작일자 AND @계약종료일자
			   ; 

		    --결과조회
			SELECT A.*		          
		           ,(A.적립액+A.MPOVR적립액) AS 총적립액
		           ,(CASE WHEN A.분급여부 = '분급' AND A.총지급회차 > 1 THEN '분급추가지급' ELSE '' END) AS 자료구분
		           ,ISNULL(C.사원명,'') AS 지점장명
			  FROM #임시 AS A 
			       LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.지점장사원코드 = C.사원코드
			ORDER BY A.지급년월, A.보험사코드, A.본부, A.지사, A.지점코드, A.팀코드, A.증권번호, A.납입회차
			;
		END
		ELSE
		BEGIN
		     --대상조회
			 SELECT A.지급년월, A.보험사코드, A.사원코드, A.위촉일자, A.해촉일자, A.해촉대상자
                    ,(CASE WHEN A.해촉대상자 = 'Y' THEN dbo.UFN_GET_해촉차월수(A.사원코드, A.지급년월+'01') ELSE 0 END) AS 해촉차월수
		            ,A.지급대상자, A.분할지급건대상자, A.분급지급여부
                    ,A.분급대상자, A.지점장분급대상자, A.갱신거부자
                    ,A.증권번호, A.수수료명, A.계약일자, A.납입회차, A.총지급회차
                    ,A.분급회차
                    ,(CASE WHEN A.분급회차 = 12 THEN '분급' ELSE '' END) AS 분급여부
		            ,A.공유율
		            ,(CASE WHEN ISNULL(A.계약이관구분,'') = '01' THEN '이관' ELSE '' END) AS 계약이관여부
		            ,A.보험사지급액, A.FP기준금액, A.실지급액, ROUND(A.지급액,0,1) AS 지급액
					,(CASE WHEN A.지급대상자 = 'N' AND A.지급액 > 0 THEN 0 ELSE ROUND(A.지급액,0,1) END) AS 최종지급액
		            ,CONVERT(NUMERIC(18,0),ROUND(A.적립액,0,1)) AS 적립액
		            ,A.지점장사원코드		
		            ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR지급액,0,1)) AS MPOVR지급액
		            ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR적립액,0,1)) AS MPOVR적립액
		            ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR기준금액,0,1)) AS MPOVR기준금액
		            ,(A.MPOVR기준지급율 * 100) AS MPOVR기준지급율
		            ,(A.MPOVR지급율 * 100) AS MPOVR지급율
		            ,(A.MPOVR적립율 * 100) AS MPOVR적립율
					,A.증번ID
					,A.지점코드,A.팀코드
				    ,B.점포명, B.본부, B.본부명, B.지사, B.지사명, B.지점명, B.팀명
				    ,C.NM_CODE AS 보험사명
				    ,S.사원명
               INTO #임시2
			   FROM Pay_지급수수료_타생손보_일반_이력 A (NOLOCK)
			        INNER JOIN F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드
			        INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
			        INNER JOIN 사원마스터  S (NOLOCK) ON A.사원코드 = S.사원코드
			  WHERE A.지급년월 = @지급년월
			    AND A.증권번호 LIKE @증권번호+'%'					  
			    AND  (CASE WHEN @FP사원 = '' THEN '1' ELSE A.사원코드 END)
			       = (CASE WHEN @FP사원 = '' THEN '1' ELSE @FP사원 END)
     		    AND A.납입회차 BETWEEN @시작회차 AND @종료회차
			    --AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
			    AND (CASE WHEN ISNULL(A.계약일자,'') = '' THEN @계약시작일자 
				          ELSE (CASE WHEN A.계약일자 = '' THEN @계약시작일자 ELSE A.계약일자 END) 
						  END) BETWEEN @계약시작일자 AND @계약종료일자
			   ;

		    --결과조회
			SELECT A.*		          
		           ,(A.적립액+A.MPOVR적립액) AS 총적립액
		           ,(CASE WHEN A.분급여부 = '분급' AND A.총지급회차 > 1 THEN '분급추가지급' ELSE '' END) AS 자료구분
		           ,ISNULL(C.사원명,'') AS 지점장명
			  FROM #임시2 AS A 
			       LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.지점장사원코드 = C.사원코드
			ORDER BY A.지급년월, A.보험사코드, A.본부, A.지사, A.지점코드, A.팀코드, A.증권번호, A.납입회차
			;
		END
	  END
	  ELSE  --회사전체가 아닌 경우 조회
	  BEGIN
			IF ISNULL(@계약시작일자,'19000101') = '19000101'
			BEGIN
		         --대상조회
			     SELECT A.지급년월, A.보험사코드, A.사원코드, A.위촉일자, A.해촉일자, A.해촉대상자
                        ,(CASE WHEN A.해촉대상자 = 'Y' THEN dbo.UFN_GET_해촉차월수(A.사원코드, A.지급년월+'01') ELSE 0 END) AS 해촉차월수
		                ,A.지급대상자, A.분할지급건대상자, A.분급지급여부
                        ,A.분급대상자, A.지점장분급대상자, A.갱신거부자
                        ,A.증권번호, A.수수료명, A.계약일자, A.납입회차, A.총지급회차
                        ,A.분급회차
                        ,(CASE WHEN A.분급회차 = 12 THEN '분급' ELSE '' END) AS 분급여부
		                ,A.공유율
		                ,(CASE WHEN ISNULL(A.계약이관구분,'') = '01' THEN '이관' ELSE '' END) AS 계약이관여부
		                ,A.보험사지급액, A.FP기준금액, A.실지급액, ROUND(A.지급액,0,1) AS 지급액
			     		,(CASE WHEN A.지급대상자 = 'N' AND A.지급액 > 0 THEN 0 ELSE ROUND(A.지급액,0,1) END) AS 최종지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.적립액,0,1)) AS 적립액
		                ,A.지점장사원코드		
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR지급액,0,1)) AS MPOVR지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR적립액,0,1)) AS MPOVR적립액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR기준금액,0,1)) AS MPOVR기준금액
		                ,(A.MPOVR기준지급율 * 100) AS MPOVR기준지급율
		                ,(A.MPOVR지급율 * 100) AS MPOVR지급율
		                ,(A.MPOVR적립율 * 100) AS MPOVR적립율
			     		,A.증번ID
			     		,A.지점코드,A.팀코드
			     	    ,B.점포명, B.본부, B.본부명, B.지사, B.지사명, B.지점명, B.팀명
			     	    ,C.NM_CODE AS 보험사명
			     	    ,S.사원명
                   INTO #임시3
			       FROM Pay_지급수수료_타생손보_일반_이력 A (NOLOCK)
			            INNER JOIN F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드
			            INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
			            INNER JOIN 사원마스터  S (NOLOCK) ON A.사원코드 = S.사원코드
			      WHERE A.지급년월 = @지급년월
			        AND A.증권번호 LIKE @증권번호+'%'					  
			        AND  (CASE WHEN @FP사원 = '' THEN '1' ELSE A.사원코드 END)
			           = (CASE WHEN @FP사원 = '' THEN '1' ELSE @FP사원 END)
     		        AND A.납입회차 BETWEEN @시작회차 AND @종료회차
			        --AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
			        AND (CASE WHEN ISNULL(A.계약일자,'') = '' THEN @계약시작일자 
				          ELSE (CASE WHEN A.계약일자 = '' THEN @계약시작일자 ELSE A.계약일자 END) 
						  END) BETWEEN @계약시작일자 AND @계약종료일자
			       ; 

		         --결과조회
			     SELECT A.*		          
		               ,(A.적립액+A.MPOVR적립액) AS 총적립액
		               ,(CASE WHEN A.분급여부 = '분급' AND A.총지급회차 > 1 THEN '분급추가지급' ELSE '' END) AS 자료구분
		               ,ISNULL(C.사원명,'') AS 지점장명
			      FROM #임시3 AS A 
			           LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.지점장사원코드 = C.사원코드
			    ORDER BY A.지급년월, A.보험사코드, A.본부, A.지사, A.지점코드, A.팀코드, A.증권번호, A.납입회차
			      ;
			END
			ELSE
			BEGIN
		         --대상조회
			     SELECT A.지급년월, A.보험사코드, A.사원코드, A.위촉일자, A.해촉일자, A.해촉대상자
                        ,(CASE WHEN A.해촉대상자 = 'Y' THEN dbo.UFN_GET_해촉차월수(A.사원코드, A.지급년월+'01') ELSE 0 END) AS 해촉차월수
		                ,A.지급대상자, A.분할지급건대상자, A.분급지급여부
                        ,A.분급대상자, A.지점장분급대상자, A.갱신거부자
                        ,A.증권번호, A.수수료명, A.계약일자, A.납입회차, A.총지급회차
                        ,A.분급회차
                        ,(CASE WHEN A.분급회차 = 12 THEN '분급' ELSE '' END) AS 분급여부
		                ,A.공유율
		                ,(CASE WHEN ISNULL(A.계약이관구분,'') = '01' THEN '이관' ELSE '' END) AS 계약이관여부
		                ,A.보험사지급액, A.FP기준금액, A.실지급액, ROUND(A.지급액,0,1) AS 지급액
			     		,(CASE WHEN A.지급대상자 = 'N' AND A.지급액 > 0 THEN 0 ELSE ROUND(A.지급액,0,1) END) AS 최종지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.적립액,0,1)) AS 적립액
		                ,A.지점장사원코드		
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR지급액,0,1)) AS MPOVR지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR적립액,0,1)) AS MPOVR적립액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR기준금액,0,1)) AS MPOVR기준금액
		                ,(A.MPOVR기준지급율 * 100) AS MPOVR기준지급율
		                ,(A.MPOVR지급율 * 100) AS MPOVR지급율
		                ,(A.MPOVR적립율 * 100) AS MPOVR적립율
			     		,A.증번ID
			     		,A.지점코드,A.팀코드
			     	    ,B.점포명, B.본부, B.본부명, B.지사, B.지사명, B.지점명, B.팀명
			     	    ,C.NM_CODE AS 보험사명
			     	    ,S.사원명
                   INTO #임시4
			       FROM Pay_지급수수료_타생손보_일반_이력 A (NOLOCK)
			            INNER JOIN F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드
			            INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
			            INNER JOIN 사원마스터  S (NOLOCK) ON A.사원코드 = S.사원코드
			      WHERE A.지급년월 = @지급년월
			        AND A.증권번호 LIKE @증권번호+'%'					  
			        AND  (CASE WHEN @FP사원 = '' THEN '1' ELSE A.사원코드 END)
			           = (CASE WHEN @FP사원 = '' THEN '1' ELSE @FP사원 END)
     		        AND A.납입회차 BETWEEN @시작회차 AND @종료회차
			        --AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자			    
			        AND (CASE WHEN ISNULL(A.계약일자,'') = '' THEN @계약시작일자 
				              ELSE (CASE WHEN A.계약일자 = '' THEN @계약시작일자 ELSE A.계약일자 END) 
				    		  END) BETWEEN @계약시작일자 AND @계약종료일자
			       ;

		         --결과조회
			     SELECT A.*		          
		                ,(A.적립액+A.MPOVR적립액) AS 총적립액
		                ,(CASE WHEN A.분급여부 = '분급' AND A.총지급회차 > 1 THEN '분급추가지급' ELSE '' END) AS 자료구분
		                ,ISNULL(C.사원명,'') AS 지점장명
			       FROM #임시4 AS A 
			            LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.지점장사원코드 = C.사원코드
			     ORDER BY A.지급년월, A.보험사코드, A.본부, A.지사, A.지점코드, A.팀코드, A.증권번호, A.납입회차
			     ;
			END
	  END
		--PRINT getdate()
	END
   ELSE  --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
   BEGIN
        IF ISNULL(@증권번호,'') = '' 
		BEGIN
		         --대상조회
			     SELECT A.지급년월, A.보험사코드, A.사원코드, A.위촉일자, A.해촉일자, A.해촉대상자
                        ,(CASE WHEN A.해촉대상자 = 'Y' THEN dbo.UFN_GET_해촉차월수(A.사원코드, A.지급년월+'01') ELSE 0 END) AS 해촉차월수
		                ,A.지급대상자, A.분할지급건대상자, A.분급지급여부
                        ,A.분급대상자, A.지점장분급대상자, A.갱신거부자
                        ,A.증권번호, A.수수료명, A.계약일자, A.납입회차, A.총지급회차
                        ,A.분급회차
                        ,(CASE WHEN A.분급회차 = 12 THEN '분급' ELSE '' END) AS 분급여부
		                ,A.공유율
		                ,(CASE WHEN ISNULL(A.계약이관구분,'') = '01' THEN '이관' ELSE '' END) AS 계약이관여부
		                ,A.보험사지급액, A.FP기준금액, A.실지급액, ROUND(A.지급액,0,1) AS 지급액
			     		,(CASE WHEN A.지급대상자 = 'N' AND A.지급액 > 0 THEN 0 ELSE ROUND(A.지급액,0,1) END) AS 최종지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.적립액,0,1)) AS 적립액
		                ,A.지점장사원코드		
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR지급액,0,1)) AS MPOVR지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR적립액,0,1)) AS MPOVR적립액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR기준금액,0,1)) AS MPOVR기준금액
		                ,(A.MPOVR기준지급율 * 100) AS MPOVR기준지급율
		                ,(A.MPOVR지급율 * 100) AS MPOVR지급율
		                ,(A.MPOVR적립율 * 100) AS MPOVR적립율
			     		,A.증번ID
			     		,A.지점코드,A.팀코드
			     	    ,B.점포명, B.본부, B.본부명, B.지사, B.지사명, B.지점명, B.팀명
			     	    ,C.NM_CODE AS 보험사명
			     	    ,S.사원명
                   INTO #임시5
			       FROM Pay_지급수수료_타생손보_일반_이력 A (NOLOCK)
			            INNER JOIN F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드
			            INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
			            INNER JOIN 사원마스터  S (NOLOCK) ON A.사원코드 = S.사원코드
			      WHERE A.지급년월 = @지급년월
			        AND  (CASE WHEN @FP사원 = '' THEN '1' ELSE A.사원코드 END)
			           = (CASE WHEN @FP사원 = '' THEN '1' ELSE @FP사원 END)
     		        AND A.납입회차 BETWEEN @시작회차 AND @종료회차
			        --AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자			    
			        AND (CASE WHEN ISNULL(A.계약일자,'') = '' THEN @계약시작일자 
				              ELSE (CASE WHEN A.계약일자 = '' THEN @계약시작일자 ELSE A.계약일자 END) 
				    		  END) BETWEEN @계약시작일자 AND @계약종료일자
			       ;

		         --결과조회
			     SELECT A.*		          
		                ,(A.적립액+A.MPOVR적립액) AS 총적립액
		                ,(CASE WHEN A.분급여부 = '분급' AND A.총지급회차 > 1 THEN '분급추가지급' ELSE '' END) AS 자료구분
		                ,ISNULL(C.사원명,'') AS 지점장명
			       FROM #임시5 AS A 
			            LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.지점장사원코드 = C.사원코드
			     ORDER BY A.지급년월, A.보험사코드, A.본부, A.지사, A.지점코드, A.팀코드, A.증권번호, A.납입회차
			     ;
	    END
		ELSE 
	    BEGIN
		         --대상조회
			     SELECT A.지급년월, A.보험사코드, A.사원코드, A.위촉일자, A.해촉일자, A.해촉대상자
                        ,(CASE WHEN A.해촉대상자 = 'Y' THEN dbo.UFN_GET_해촉차월수(A.사원코드, A.지급년월+'01') ELSE 0 END) AS 해촉차월수
		                ,A.지급대상자, A.분할지급건대상자, A.분급지급여부
                        ,A.분급대상자, A.지점장분급대상자, A.갱신거부자
                        ,A.증권번호, A.수수료명, A.계약일자, A.납입회차, A.총지급회차
                        ,A.분급회차
                        ,(CASE WHEN A.분급회차 = 12 THEN '분급' ELSE '' END) AS 분급여부
		                ,A.공유율
		                ,(CASE WHEN ISNULL(A.계약이관구분,'') = '01' THEN '이관' ELSE '' END) AS 계약이관여부
		                ,A.보험사지급액, A.FP기준금액, A.실지급액, ROUND(A.지급액,0,1) AS 지급액
			     		,(CASE WHEN A.지급대상자 = 'N' AND A.지급액 > 0 THEN 0 ELSE ROUND(A.지급액,0,1) END) AS 최종지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.적립액,0,1)) AS 적립액
		                ,A.지점장사원코드		
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR지급액,0,1)) AS MPOVR지급액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR적립액,0,1)) AS MPOVR적립액
		                ,CONVERT(NUMERIC(18,0),ROUND(A.MPOVR기준금액,0,1)) AS MPOVR기준금액
		                ,(A.MPOVR기준지급율 * 100) AS MPOVR기준지급율
		                ,(A.MPOVR지급율 * 100) AS MPOVR지급율
		                ,(A.MPOVR적립율 * 100) AS MPOVR적립율
			     		,A.증번ID
			     		,A.지점코드,A.팀코드
			     	    ,B.점포명, B.본부, B.본부명, B.지사, B.지사명, B.지점명, B.팀명
			     	    ,C.NM_CODE AS 보험사명
			     	    ,S.사원명
                   INTO #임시6
			       FROM Pay_지급수수료_타생손보_일반_이력 A (NOLOCK)
			            INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
			            INNER JOIN 사원마스터  S (NOLOCK) ON A.사원코드 = S.사원코드
						LEFT OUTER JOIN 점포마스터V B (NOLOCK) ON A.점포코드 = B.점포코드
			      WHERE A.증권번호 = @증권번호
				    AND A.지급년월 BETWEEN @조회시작년월 AND @조회종료년월
			        AND  (CASE WHEN @FP사원 = '' THEN '1' ELSE A.사원코드 END)
			           = (CASE WHEN @FP사원 = '' THEN '1' ELSE @FP사원 END)
     		        --AND A.납입회차 BETWEEN @시작회차 AND @종료회차
			        --AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
			       ;

		         --결과조회
			     SELECT A.*		          
		                ,(A.적립액+A.MPOVR적립액) AS 총적립액
		                ,(CASE WHEN A.분급여부 = '분급' AND A.총지급회차 > 1 THEN '분급추가지급' ELSE '' END) AS 자료구분
		                ,ISNULL(C.사원명,'') AS 지점장명
			       FROM #임시6 AS A 
			            LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.지점장사원코드 = C.사원코드
			     ORDER BY A.지급년월, A.보험사코드, A.본부, A.지사, A.지점코드, A.팀코드, A.증권번호, A.납입회차
	    END
	END --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
   /******************************************************************************************************
                                      3. 결과 조회 (끝)
    ******************************************************************************************************/

END



