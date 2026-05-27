-- =============================================
-- Author: 임준용
-- Create date: 2020.03.18
-- Description:	FC 미환수관리 - 조회

-- EXEC P_Pay_미환수마스터_조회 'M','0000000003','0000000003','','20200331','M213959'
-- EXEC P_Pay_미환수마스터_조회 'D','0000000003','','','20200331','M213959'
-- EXEC P_Pay_미환수마스터_조회 'DA','0000000003','0000000003','20200229','20200331','M213959'

-- EXEC P_Pay_미환수마스터_조회 'M','0000004683','0000004683','','20211031',''


-- EXEC P_Pay_미환수마스터_조회 'M',N'0000000010',N'0000000010',N'20221018',N''
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_미환수마스터_조회](
    @구분        VARCHAR(2) = '' -- M:마스터,D:상세,DA:상세-사원전체
    ,@본부코드   VARCHAR(10) = ''
    ,@점포코드   VARCHAR(10) = ''
    ,@시작일자   VARCHAR(8) = '' -- DA에서만 사용
    ,@종료일자   VARCHAR(8) = ''
    ,@사원코드   VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @사원코드 = ISNULL(@사원코드, '')
    SET @종료일자 = CASE WHEN ISNULL(@종료일자,'') = '' THEN ISNULL(@시작일자,'') ELSE ISNULL(@종료일자,'') END

    /* 신전산 수정전 로직
	IF @구분 = 'M' --- MASTER 조회
	BEGIN

		SELECT A.사원코드, MAX(미환수일자) 미환수일자, COUNT(*) 건수
		INTO	#미환수최종리스트
		FROM	PAY_미환수마스터V AS A (NOLOCK)
				INNER JOIN F_ORG_TOPDOWN_과거시점조직연동(@점포코드, @종료일자) AS B
				ON A.직상점포코드 = B.점포코드
		WHERE	미환수일자 <= @종료일자
		AND		A.사원코드 LIKE @사원코드 + '%'
		GROUP BY A.사원코드


		SELECT	A.사원코드, A.사원명, B.본부명, B.지사명, B.지점명, B.팀명, C.건수, 전일금액, 환수금액, 당일금액
		FROM	PAY_미환수마스터V AS A (NOLOCK)
				INNER JOIN F_ORG_TOPDOWN_과거시점조직연동(@점포코드, @종료일자) AS B
				ON A.직상점포코드 = B.점포코드
				INNER JOIN #미환수최종리스트 C ON A.사원코드 = C.사원코드
		WHERE	A.미환수일자 = C.미환수일자
		--AND		A.사원코드 LIKE @사원코드 + '%'
		--GROUP BY A.사원코드, A.사원명, B.본부명, B.지사명, B.지점명, B.팀명
	END -- END OF IF @구분 : M

	IF @구분 = 'T' --- MASTER 상세 조회
	BEGIN
		SELECT	'I' AS 구분, A.사원코드, A.사원명, A.미환수일자, A.전일금액, A.환수금액, A.당일금액, A.비고
		FROM	PAY_미환수마스터V AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		ORDER BY 미환수일자 DESC
	END -- END OF IF @구분 : T
    */

    DECLARE
        @S조회구분  VARCHAR(10) = ''

    CREATE TABLE #TMP_결과(
        미환수_본부코드 VARCHAR(10)
        ,미환수일자     VARCHAR(10)
        ,사원코드       VARCHAR(15)
        ,사원명         VARCHAR(50)
        ,업무구분       VARCHAR(10)
        ,전일금액       NUMERIC(18,0)
        ,환수금액       NUMERIC(18,0)
        ,당일금액       NUMERIC(18,0)
        ,비고           VARCHAR(255)
        ,사업단         VARCHAR(10)
        ,사업단명       VARCHAR(50)
        ,본부           VARCHAR(10)
        ,본부명         VARCHAR(50)
        ,지점           VARCHAR(10)
        ,지점명         VARCHAR(50)
        ,센터           VARCHAR(10)
        ,센터명         VARCHAR(50)
        ,팀             VARCHAR(10)
        ,팀명           VARCHAR(50)
    )

    SELECT  A.사원코드,A.사원명,B.사업단,B.사업단명,B.본부,B.본부명
            ,B.지점,B.지점명,B.센터,B.센터명,B.팀,B.팀명
    INTO    #TMP_대상사원
    FROM    사원마스터V AS A WITH(NOLOCK)
    INNER JOIN
            dbo.F_ORG_TopDown(@점포코드) AS B
    ON      A.직상점포코드 = B.점포코드

    IF @사원코드 <> '' AND @구분 <> 'DA'
    BEGIN
        DELETE FROM #TMP_대상사원 WHERE 사원코드 <> @사원코드
    END -- END OF IF

    IF @구분 = 'D' -- 상세는 사원코드로
    BEGIN
        DELETE FROM #TMP_대상사원

        INSERT INTO #TMP_대상사원(
            사원코드,사원명,사업단,사업단명,본부,본부명
            ,지점,지점명,센터,센터명,팀,팀명
        )
        SELECT  사원코드,사원명,사업단,사업단명,본부,본부명
                ,지점,지점명,센터,센터명,팀,팀명
        FROM    사원마스터V WITH(NOLOCK)
        WHERE   사원코드 = @사원코드
    END

    /*
		미환수마스터_메가 사용 사업단
		0000002202	메가제이케이 (2020.04.21기준 사용종료)
		0000000002	메가라펫	 (2020.04.21기준 사용종료)
		0000000767	메가솔로몬	
		0000000008	미래라이프
		0000000012	메가웰스

        0000004683 메가에프 "미환수마스터_메가에프" 테이블 사용 2021.10.13 추가
	*/
    SET @S조회구분 = CASE
                        WHEN @본부코드 IN ('0000000767','0000000008','0000000012') THEN '분리'
                        WHEN @본부코드 = '0000004683' THEN '메가에프'
                        ELSE '통합'
                     END

	IF @S조회구분 = '분리'
	BEGIN
		INSERT INTO #TMP_결과(
			미환수_본부코드,미환수일자,사원코드,사원명,업무구분,전일금액
			,환수금액,당일금액,비고,사업단,사업단명,본부
			,본부명,지점,지점명,센터,센터명,팀,팀명
		)
		SELECT  A.본부코드,A.미환수일자,A.사원코드,사원명,A.업무구분,A.전일금액
				,A.환수금액,A.당일금액,A.비고,B.사업단,B.사업단명,B.본부
				,B.본부명,B.지점,B.지점명,B.센터,B.센터명,B.팀,B.팀명
		FROM    미환수마스터_메가 AS A WITH(NOLOCK)
		INNER JOIN
				#TMP_대상사원 AS B
		ON      A.사원코드 = B.사원코드
		WHERE   미환수일자 <= @종료일자
	END
    ELSE IF @S조회구분 = '메가에프'
	BEGIN
		INSERT INTO #TMP_결과(
			미환수_본부코드,미환수일자,사원코드,사원명,업무구분,전일금액
			,환수금액,당일금액,비고,사업단,사업단명,본부
			,본부명,지점,지점명,센터,센터명,팀,팀명
		)
		SELECT  A.본부코드,A.미환수일자,A.사원코드,사원명,A.업무구분,A.전일금액
				,A.환수금액,A.당일금액,A.비고,B.사업단,B.사업단명,B.본부
				,B.본부명,B.지점,B.지점명,B.센터,B.센터명,B.팀,B.팀명
		FROM    미환수마스터_메가에프 AS A WITH(NOLOCK)
		INNER JOIN
				#TMP_대상사원 AS B
		ON      A.사원코드 = B.사원코드
		WHERE   미환수일자 <= @종료일자
	END
	ELSE
	BEGIN
		INSERT INTO #TMP_결과(
			미환수_본부코드,미환수일자,사원코드,사원명,업무구분,전일금액
			,환수금액,당일금액,비고,사업단,사업단명,본부
			,본부명,지점,지점명,센터,센터명,팀,팀명
		)
		SELECT  A.본부코드,A.미환수일자,A.사원코드,사원명
				,'' AS 업무구분
				,A.전일금액,A.환수금액,A.당일금액,A.비고,B.사업단,B.사업단명
				,B.본부,B.본부명,B.지점,B.지점명,B.센터,B.센터명,B.팀,B.팀명
		FROM    미환수마스터 AS A WITH(NOLOCK)
		INNER JOIN
				#TMP_대상사원 AS B
		ON      A.사원코드 = B.사원코드
		WHERE   미환수일자 <= @종료일자
	END --- END OF IF-ELSE

   
    IF  @구분 = 'M' -- 마스터
    BEGIN
		truncate table #TMP_결과

		IF @S조회구분 = '분리'
		BEGIN
			INSERT INTO #TMP_결과(
				미환수_본부코드,미환수일자,사원코드,사원명,업무구분,전일금액
				,환수금액,당일금액,비고,사업단,사업단명,본부
				,본부명,지점,지점명,센터,센터명,팀,팀명
			)
			SELECT  B.사업단,A.미환수일자,A.사원코드,사원명,A.업무구분,A.전일금액
					,A.환수금액,A.당일금액,A.비고,B.사업단,B.사업단명,B.본부
					,B.본부명,B.지점,B.지점명,B.센터,B.센터명,B.팀,B.팀명
			FROM    미환수마스터_메가 AS A WITH(NOLOCK)
			INNER JOIN
					#TMP_대상사원 AS B
			ON      A.사원코드 = B.사원코드
            WHERE	A.미환수일자 <= @종료일자
		END
        IF @S조회구분 = '메가에프'
		BEGIN
			INSERT INTO #TMP_결과(
				미환수_본부코드,미환수일자,사원코드,사원명,업무구분,전일금액
				,환수금액,당일금액,비고,사업단,사업단명,본부
				,본부명,지점,지점명,센터,센터명,팀,팀명
			)
			SELECT  B.사업단,A.미환수일자,A.사원코드,사원명,A.업무구분,A.전일금액
					,A.환수금액,A.당일금액,A.비고,B.사업단,B.사업단명,B.본부
					,B.본부명,B.지점,B.지점명,B.센터,B.센터명,B.팀,B.팀명
			FROM    미환수마스터_메가에프 AS A WITH(NOLOCK)
			INNER JOIN
					#TMP_대상사원 AS B
			ON      A.사원코드 = B.사원코드
            WHERE	A.미환수일자 <= @종료일자
		END
		ELSE
		BEGIN
			INSERT INTO #TMP_결과(
				미환수_본부코드,미환수일자,사원코드,사원명,업무구분,전일금액
				,환수금액,당일금액,비고,사업단,사업단명,본부
				,본부명,지점,지점명,센터,센터명,팀,팀명
			)
			SELECT  B.사업단,A.미환수일자,A.사원코드,사원명
					,'' AS 업무구분
					,A.전일금액,A.환수금액,A.당일금액,A.비고,B.사업단,B.사업단명
					,B.본부,B.본부명,B.지점,B.지점명,B.센터,B.센터명,B.팀,B.팀명
			FROM    미환수마스터 AS A WITH(NOLOCK)
			INNER JOIN
					#TMP_대상사원 AS B
			ON      A.사원코드 = B.사원코드
            WHERE	A.미환수일자 <= @종료일자
		END --- END OF IF-ELSE

        SELECT  미환수_본부코드,사원코드,사원명,미환수일자
               -- ,(SELECT COUNT(*) FROM #TMP_결과 WHERE 사원코드 = A.사원코드) AS 건수
                ,전일금액,환수금액,당일금액,업무구분,사업단,사업단명
                ,본부,본부명,지점,지점명,센터,센터명,팀,팀명
		into	#집계
        FROM    #TMP_결과 AS A
        WHERE   미환수일자 = (SELECT MAX(미환수일자) FROM #TMP_결과 WHERE 사원코드 = A.사원코드)
		
		if @S조회구분 = '분리'
			select	*,(SELECT COUNT(*) FROM #TMP_결과 WHERE 사원코드 = A.사원코드) AS 건수
			from	#집계 a
		else
			select	*,(SELECT COUNT(*) FROM #TMP_결과 WHERE 사원코드 = A.사원코드) AS 건수
			from	#집계 a
			-- where	미환수일자 <= @종료일자
        RETURN
    END -- END OF IF
    
    IF  @구분 = 'D' -- 상세
    BEGIN

        SELECT * FROM #TMP_결과 ORDER BY 미환수일자 DESC

        RETURN
    END -- END OF IF

    IF  @구분 = 'DA' -- 상세
    BEGIN
        SELECT  *
        FROM    #TMP_결과
        WHERE   미환수일자 >= @시작일자
        ORDER BY 사원코드,미환수일자 DESC

        RETURN
    END -- END OF IF
END
