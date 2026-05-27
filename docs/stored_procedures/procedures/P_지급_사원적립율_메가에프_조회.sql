-- 구 vfc -> 신 vfc 이관 2021.03.08 완료
-- =============================================
-- Author:		임준용
-- Create date: 2017-03-08
-- Description:	사원별 적립 규정 조회

-- 화면 : 수수료 > 수수료규정 > 사원적립율등록_시점별, PayEmpReserveF.xfdl, 2018-03-08 기준
-- EXEC P_지급_사원적립율_메가에프_조회  'PRE', '20210825', '0000000017', '0000000059', '0000000267', '', '', ''
-- EXEC P_지급_사원적립율_시점별_조회 'LIST','20180308','0000000226','','','',''
-- EXEC P_지급_사원적립율_시점별_조회 'PRE','20180308','0000000226','','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_지급_사원적립율_메가에프_조회](
	 @구분      VARCHAR(10) = '' -- LIST:일반조회, PRE:전월자료조회
    ,@업적년월 VARCHAR(8)  = ''
	,@사업단코드 VARCHAR(10) = '' 	
	,@본부코드 VARCHAR(10) = '' 	
	,@지점코드 VARCHAR(10) = '' 	
	,@센터코드   VARCHAR(10) = '' 	
	,@사원코드 VARCHAR(10) = ''   
    ,@직급명   VARCHAR(20) = '' --본부장/사업단장/지점장/팀장/센터장/FC
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
        @마감일자    VARCHAR(8)   = ''	
        ,@N직급코드   VARCHAR(10)  = ''

    SET @본부코드 = CASE WHEN @본부코드 in('','00000','null','undefined') THEN '%' ELSE @본부코드 END
    SET @지점코드 = CASE WHEN @지점코드 in('','00000','null','undefined') THEN '%' ELSE @지점코드 END
    SET @센터코드   = CASE WHEN @센터코드 in('','00000','null','undefined')   THEN '%' ELSE @센터코드 END
    SET @직급명   = CASE WHEN @직급명 in('','00000','null','undefined')   THEN '%' ELSE @직급명 END

    --마감일자 = 업적년월 말일자
    SELECT @마감일자 = CONVERT(VARCHAR(8), DATEADD(DD,-1,DATEADD(MM,1,LEFT(@업적년월,6)+'01')),112);
  
    -- 0.임시테이블 생성 -----------------------------------
    CREATE TABLE #TMP_대상사원(
        사원코드   VARCHAR(9)  NULL,
        사원명     VARCHAR(50) NULL,
        본부코드   VARCHAR(10) NULL,
        본부명     VARCHAR(50) NULL,	
        지사코드   VARCHAR(10) NULL,
        지사명     VARCHAR(50) NULL,	
        지점코드   VARCHAR(10) NULL,
        지점명     VARCHAR(50) NULL,	
        센터코드	   VARCHAR(10) NULL,
        센터명       VARCHAR(50) NULL
    )
    CREATE NONCLUSTERED INDEX AA_IDX ON #TMP_대상사원(사원코드);

    -- 1. 조회 조건에 맞는 조직(사원) 임시 저장 --------------------------------
    IF @사원코드 = ''
    BEGIN
        INSERT INTO #TMP_대상사원(사원코드, 사원명, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명)
        SELECT A.사원코드, A.사원명, A.사업단, A.사업단명, A.본부, A.본부명, A.지점, A.지점명, A.센터, A.센터명
        FROM   사원점포변경이력_시점별V A (NOLOCK)
        WHERE  A.사업단 = @사업단코드
        AND    (@마감일자 BETWEEN A.시작년월 AND A.종료년월) -- 업적년월 말일자 기준
        AND    A.본부 LIKE @본부코드
        AND    A.지점 LIKE @지점코드
        AND    A.센터 LIKE @센터코드
    END
    ELSE
    BEGIN
        INSERT INTO #TMP_대상사원(사원코드, 사원명, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명)
        SELECT A.사원코드, A.사원명, A.사업단, A.사업단명, A.본부, A.본부명, A.지점, A.지점명, A.센터, A.센터명
        FROM   사원점포변경이력_시점별V A (NOLOCK)
        WHERE  @마감일자 BETWEEN A.시작년월 AND A.종료년월 -- 업적년월 말일자 기준
        AND    A.사원코드 = @사원코드
    END -- END OF IF-ELSE
    
    -- 2.자료 조회 ------------------------------------------------
     -- 조직(사원)별 조회시
    IF @구분 = 'LIST'
    BEGIN
        SELECT  ISNULL(B.SEQ, 0) AS SEQ
                ,A.본부코드 AS 사업단코드, A.본부명 AS 사업단명
                ,A.지사코드 AS 본부코드,ISNULL(A.지사명, '') AS 본부명
                ,A.지점코드,ISNULL(A.지점명, '') AS 지점명
                ,A.센터코드 ,ISNULL(A.센터명, '')  AS 센터명
                ,A.사원코드, A.사원명
                ,(CASE WHEN (ISNULL(C.해촉일자,'') <> '' AND ISNULL(C.해촉일자,'') <= @마감일자)
                        THEN '002'--'해촉'
                        ELSE C.재직구분
                        END) AS 재직구분

                ,ISNULL(G.NM_CODE,'') AS 직책명

                -- 지급_사원적립율
                ,B.시작일자,B.종료일자,B.적립율,B.적립금한도액,B.비고 
                ,B.등록자,B.수정자,
                (CASE WHEN ISNULL(B.SEQ, 0) = 0 THEN 'Y' ELSE '' END) AS 구분    --Y:해당 업적년월 규정 없는 사원 (파란색 표시)
		FROM    #TMP_대상사원 AS A
        LEFT OUTER JOIN
                지급_사원적립율_메가에프 AS B (NOLOCK)
        ON      A.사원코드 = B.사원코드
        AND     (@마감일자 BETWEEN B.시작일자 AND B.종료일자)
        LEFT OUTER JOIN
                사원마스터 AS C (NOLOCK)
        ON      A.사원코드 = C.사원코드 --사원마스터V(사용하지 않음)
        LEFT OUTER JOIN
                사원_직급변경이력 AS F (NOLOCK)
        ON      C.사원코드 = F.사원코드
        AND     (@마감일자 BETWEEN F.시작일자 AND F.종료일자)
        LEFT OUTER JOIN
                SY_HRCODE AS G (NOLOCK)
        ON      F.직급코드 = G.CD_CODE AND G.CL_CODE = 'IS10'
		-- ORDER BY A.본부코드, A.지사코드, A.지점코드, A.팀코드, A.사원코드
	    ORDER BY 사업단코드, 본부코드, 지점코드, 센터코드, 사원코드

    END --END OF IF : 조회

    -- (업적년월 -1달 가져오기)
    IF @구분 = 'PRE'
    BEGIN
       --0. 당월규정확인
       IF EXISTS(
           SELECT 'X'
           FROM #TMP_대상사원 AS YA
           INNER JOIN 지급_사원적립율_메가에프 AS YB (NOLOCK) ON YA.사원코드 = YB.사원코드 AND LEFT(YB.시작일자,6) = LEFT(@마감일자,6)
       )
       BEGIN
           RAISERROR('당월규정이 존재하여 전월복사가 불가능합니다.',16, 1, '', '', '')
           RETURN
       END -- END OF IF

  		--1.(업적년월 -1달 가져오기) : 업적년월 기준으로 과거자료 조회
		-------------------------------------------------------------------------------------------------//시작
		SELECT  XX.사원코드,XX.적립율,XX.적립금한도액,XX.비고,XX.등록자
                ,XX.수정자
        INTO    #임시_이전적립율
        FROM    지급_사원적립율_메가에프 AS XX (NOLOCK)
        INNER JOIN
            (
                SELECT YB.사원코드, MAX(YB.종료일자) AS 종료일자
                FROM #TMP_대상사원 AS YA
                INNER JOIN
                    지급_사원적립율_메가에프 AS YB (NOLOCK)
                ON  YA.사원코드 = YB.사원코드
                AND LEFT(YB.시작일자,6) < LEFT(@마감일자,6)
                GROUP BY YB.사원코드
            ) YY
        ON  XX.사원코드 = YY.사원코드
        AND XX.종료일자 = YY.종료일자
		-------------------------------------------------------------------------------------------------//끝

		--2.업적년월 기준으로 과거자료 조회
		SELECT  0 AS SEQ --ISNULL(B.SEQ, 0) AS SEQ
				,A.본부코드 AS 사업단코드, A.본부명 AS 사업단명
                ,A.지사코드 AS 본부코드 ,ISNULL(A.지사명, '') AS 본부명
                ,A.지점코드 , ISNULL(A.지점명, '') AS 지점명
                ,A.센터코드, ISNULL(A.센터명, '')   AS 센터명
                ,A.사원코드, A.사원명
				,(CASE WHEN (ISNULL(C.해촉일자,'') <> '' AND ISNULL(C.해촉일자,'') <= @마감일자)
   	                   THEN '002'--'해촉'
   			           ELSE C.재직구분
   			           END) AS 재직구분

				,ISNULL(G.NM_CODE,'') AS 직책명

				-- 지급_사원적립율_메가에프
				,LEFT(@마감일자,6)+'01' AS 시작일자   --시작일자 = 업적년월 + '01'
				,@마감일자 AS 종료일자                --종료일자 = 업적년월 + 말일자
				,B.적립율,B.적립금한도액,B.비고 ,B.등록자,B.수정자
				,(CASE WHEN ISNULL(B.사원코드, '') = '' THEN 'Y' ELSE '' END) AS 구분    --Y:해당 업적년월 규정 없는 사원 (파란색 표시)
		FROM	#TMP_대상사원 AS A
        LEFT OUTER JOIN
                #임시_이전적립율 AS B -- (업적년월 -1달 가져오기) : 업적년월 기준으로 과거자료 조회
        ON      A.사원코드 = B.사원코드
        LEFT OUTER JOIN
                사원마스터 AS C (NOLOCK) -- 사원마스터V(사용하지 않음)
        ON      A.사원코드 = C.사원코드
        LEFT OUTER JOIN
                사원_직급변경이력 AS F (NOLOCK)
        ON      C.사원코드 = F.사원코드
        AND     (@마감일자 BETWEEN F.시작일자 AND F.종료일자)
        LEFT OUTER JOIN
                SY_HRCODE AS G (NOLOCK)
        ON      F.직급코드 = G.CD_CODE AND G.CL_CODE = 'IS10'
		-- ORDER BY A.본부코드, A.지사코드, A.지점코드, A.팀코드, A.사원코드
		ORDER BY 사업단코드, 본부코드, 지점코드, 센터코드, 사원코드
		DROP TABLE #임시_이전적립율
  END --END OF IF : 전월

END


-- SELECT * FROM 지급_사원적립율_메가에프
-- SELECT TOP 5 * FROM 사원점포변경이력_시점별V (사업단 > 본부 > 지점 > 센터 > 팀)
