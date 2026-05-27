
-- =============================================
-- Create Author:	 
-- Create date:		2020.01.09
-- Modify Author:	 
-- Description:		신계약 모집사원코드 매칭 처리
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_사업단_사원매칭_처리](
	@구분			VARCHAR(2)	= 'HU'
	,@계약구분		VARCHAR(20)	= '1'	-- 0:접수,1:정산,2:일반
	,@시작일자		VARCHAR(8)	= ''
	,@종료일자		VARCHAR(8)	= ''
	,@계약시작일자	VARCHAR(8)	= ''
	,@계약종료일자	VARCHAR(8)	= ''
	,@보험사코드	VARCHAR(10)	= ''
	,@업로드구분	VARCHAR(10)	= ''  -- 신계약, 보유계약
	,@등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@n접수상태	VARCHAR(10)

	IF @계약구분 = '0'	SET @n접수상태 = '접수'
	IF @계약구분 = '1'	SET @n접수상태 = '정산'

	SET @시작일자		= (CASE WHEN @시작일자 = 'NULL' THEN '' ELSE @시작일자 END)
	SET @종료일자		= (CASE WHEN @종료일자 = 'NULL' THEN '' ELSE @종료일자 END)
	SET @계약시작일자	= (CASE WHEN @계약시작일자 = 'NULL' THEN '' ELSE @계약시작일자 END)
	SET @계약종료일자	= (CASE WHEN @계약종료일자 = 'NULL' THEN '' ELSE @계약종료일자 END)

    IF @구분 = 'HU'  -- 사원코드 미매칭
    BEGIN
        --IF @업로드구분 = '보유계약'
		--BEGIN	     
            --모집인사용인코드 처리 
            UPDATE  A
            SET     모집사용인코드 = JC1.사용인코드
            FROM    계약마스터_GA_신계약업로드 AS A
            INNER JOIN
                    사원_사용인코드 AS JC1
            ON      A.제휴사 = JC1.보험사코드
            AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
            --WHERE   A.작업일자 BETWEEN @시작일자 AND @종료일자
			WHERE   A.작업일자 = @시작일자
            AND     A.제휴사 = @보험사코드
     		
            ---- 수금사원사용인코드 처리
            --UPDATE  A
            --SET     수금인사원코드	= JC2.사원코드
            --FROM    계약_장기보유계약업로드 AS A
            --INNER JOIN
            --        사원_사용인코드 AS JC2
            --ON      A.보험사코드 = JC2.보험사코드
            --AND     A.수금인사용인코드 = JC2.사용인코드
            --WHERE   A.작업일자 BETWEEN @시작일자 AND @종료일자
            --AND     A.보험사코드 = @보험사코드

            -- 계약마스터 반영.
            UPDATE  A
            SET		모집사원코드 = (CASE WHEN ISNULL(A.모집사원코드,'') = '' THEN JC1.사원코드 ELSE A.모집사원코드 END)
                    ,수금사원코드 = (CASE WHEN ISNULL(A.수금사원코드,'') = '' THEN JC1.사원코드 ELSE A.수금사원코드 END)
            FROM	계약마스터_GA AS A
			INNER JOIN
                    사원_사용인코드 AS JC1
            ON      A.제휴사 = JC1.보험사코드
            AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
            --INNER JOIN
            --        계약마스터_GA_신계약업로드 AS B
            --ON      A.제휴사 = B.제휴사   AND     A.증권번호 = B.증권번호  and  B.작업일자 BETWEEN @시작일자 AND @종료일자  and B.증권번호 <> ''  AND B.제휴사 = @보험사코드
           -- WHERE   
            --AND     B.계약일자 BETWEEN @시작일자 AND @종료일자
           

			-- 수수료 공유자 자료 UPDATE 및 INSERT
			-- 기존 자료 존재 시 UPDATE
			--UPDATE	A
			--SET		 사원코드     = (CASE WHEN ISNULL(A.사원코드,'') = ''     THEN B.모집인사원코드 ELSE A.사원코드 END)
			--		,수금사원코드 = (CASE WHEN ISNULL(A.수금사원코드,'') = '' THEN B.수금인사원코드 ELSE A.수금사원코드 END)
			--FROM	수수료공유자 AS A
			--INNER JOIN
			--		계약_장기보유계약업로드 AS B
            --ON		A.보험사코드 = B.보험사코드
            --AND		A.증권번호 = B.증권번호
			--WHERE	A.모집자구분 = '1'
			--AND     B.증권번호 <> ''
            --AND     B.작업일자 BETWEEN @시작일자 AND @종료일자
            --AND     B.보험사코드 = @보험사코드

			---- 기존 자료 존재하지 않을 시 INSERT
			--INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			--		,등록자, 시스템일자, 수정자, 수정일자)
			--SELECT	보험사코드
			--		,증권번호
			--		,모집인사원코드 AS 사원코드
			--		,모집인사원코드 AS 수금사원코드
			--		,'4' AS 공유구분
			--		,100 AS 공유율
			--		,'1' AS 모집자구분
			--		,'신계약업로드' AS 비고
			--		,@등록사원코드 AS 등록자
			--		,GETDATE() AS 시스템일자
			--		,@등록사원코드 AS 수정자
			--		,GETDATE() AS 수정일자
			--FROM	계약_장기보유계약업로드 AS A
			--WHERE	NOT EXISTS (
			--						SELECT	'X'
			--						FROM	수수료공유자
			--						WHERE	보험사코드 = A.보험사코드
			--						AND		증권번호 = A.증권번호
			--						AND		모집자구분 = '1'
			--					)
			--AND     A.증권번호 <> ''
            --AND     A.작업일자 BETWEEN @시작일자 AND @종료일자
            --AND     A.보험사코드 = @보험사코드

        --END
        --ELSE
        --BEGIN  -- 신계약 처리
		--
        --    IF @계약구분 IN ('0', '1')
        --    BEGIN
        --        -- 모집사원미매칭 => 매칭처리.
        --        UPDATE	A 
        --        SET		모집인사원코드 = B.사원코드  
        --        FROM	신계약마스터 AS A
		--		INNER JOIN
		--				사원_사용인코드 AS B
		--		ON		A.보험사코드 = B.보험사코드
		--		AND		A.모집인사용인코드 = B.사용인코드
        --        WHERE	A.증권번호 <> ''
        --        AND		A.접수상태 = @n접수상태
        --        AND		A.작업일자 BETWEEN @시작일자 AND @종료일자
        --        AND		A.보험사코드 = @보험사코드
		--
        --        -- 계약에 사원코드 UPDATE
        --        UPDATE	A
        --        SET		모집사원코드 = (CASE WHEN ISNULL(B.모집인사원코드, '') <> '' THEN B.모집인사원코드 ELSE A.모집사원코드 END)
        --        FROM	계약마스터 AS A
		--		INNER JOIN
		--				신계약마스터 AS B
        --        ON		A.보험사코드 = B.보험사코드
        --        AND		A.증권번호 = B.증권번호
        --        WHERE	B.증권번호 <> ''
        --        AND		B.접수상태 = @n접수상태
        --        AND		B.작업일자 BETWEEN @시작일자 AND @종료일자
        --        AND		B.보험사코드 = @보험사코드
		--		AND		ISNULL(B.모집인사원코드, '') <> ''
		--
		--		-- 수수료 공유자 자료 UPDATE 및 INSERT
		--		-- 기존 자료 존재 시 UPDATE
		--		UPDATE	A
		--		SET		 사원코드     = B.모집인사원코드
		--				,수금사원코드 = B.모집인사원코드
		--		FROM	수수료공유자 AS A
		--		INNER JOIN
		--				신계약마스터 AS B
        --        ON		A.보험사코드 = B.보험사코드
        --        AND		A.증권번호 = B.증권번호
		--		WHERE	A.모집자구분 = '1'
        --        AND   	B.증권번호 <> ''
        --        AND		B.접수상태 = @n접수상태
        --        AND		B.작업일자 BETWEEN @시작일자 AND @종료일자
        --        AND		B.보험사코드 = @보험사코드
		--		AND		ISNULL(B.모집인사원코드, '') <> ''
		--
		--		-- 기존 자료 존재하지 않을 시 INSERT
		--		INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
		--				,등록자, 시스템일자, 수정자, 수정일자)
		--		SELECT	보험사코드
		--				,증권번호
		--				,모집인사원코드 AS 사원코드
		--				,모집인사원코드 AS 수금사원코드
		--				,'4' AS 공유구분
		--				,100 AS 공유율
		--				,'1' AS 모집자구분
		--				,'신계약업로드' AS 비고
		--				,@등록사원코드 AS 등록자
		--				,GETDATE() AS 시스템일자
		--				,@등록사원코드 AS 수정자
		--				,GETDATE() AS 수정일자
		--		FROM	신계약마스터 AS A
		--		WHERE	NOT EXISTS (
		--								SELECT	'X'
		--								FROM	수수료공유자
		--								WHERE	보험사코드 = A.보험사코드
		--								AND		증권번호 = A.증권번호
		--								AND		모집자구분 = '1'
		--							)
        --        AND   	A.증권번호 <> ''
        --        AND		A.접수상태 = @n접수상태
        --        AND		A.작업일자 BETWEEN @시작일자 AND @종료일자
        --        AND		A.보험사코드 = @보험사코드
		--		AND		ISNULL(A.모집인사원코드, '') <> ''
        --    END
		--
        --    IF @계약구분 = '2'
        --    BEGIN
        --        -- 모집사원미매칭 => 매칭처리.
        --        UPDATE	A 
        --        SET		모집인사원코드 = B.사원코드  
        --        FROM	계약_일반계약업로드 AS A
        --        INNER JOIN
		--				사원_사용인코드 AS B
        --        ON		A.보험사코드 = B.보험사코드
        --        AND		A.모집인사용인코드 = B.사용인코드
        --        WHERE	A.증권번호 <> ''
        --        AND		A.영수일자 BETWEEN @계약시작일자 AND @계약종료일자
        --        AND		A.보험사코드 = @보험사코드
		--
        --        -- 계약에 사원코드 UPDATE
        --        UPDATE	A
        --        SET		모집사원코드 = (CASE WHEN ISNULL(B.모집인사원코드, '') <> '' THEN B.모집인사원코드 ELSE A.모집사원코드 END)
        --        FROM	계약마스터 AS A
        --        INNER JOIN
		--				계약_일반계약업로드 AS B
        --        ON		A.보험사코드 = B.보험사코드
        --        AND		A.증권번호 = B.증권번호
        --        WHERE	B.증권번호 <> ''
        --        AND		B.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
        --        AND		B.보험사코드 = @보험사코드
		--		AND		ISNULL(B.모집인사원코드, '') <> ''
		--
		--		-- 수수료 공유자 자료 UPDATE 및 INSERT
		--		-- 기존 자료 존재 시 UPDATE
		--		UPDATE	A
		--		SET		 사원코드     = B.모집인사원코드
		--				,수금사원코드 = B.모집인사원코드
		--		FROM	수수료공유자 AS A
		--		INNER JOIN
		--				계약_일반계약업로드 AS B
        --        ON		A.보험사코드 = B.보험사코드
        --        AND		A.증권번호 = B.증권번호
		--		WHERE	A.모집자구분 = '1'
        --        AND   	B.증권번호 <> ''
        --        AND		B.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
        --        AND		B.보험사코드 = @보험사코드
		--		AND		ISNULL(B.모집인사원코드, '') <> ''
		--
		--		-- 기존 자료 존재하지 않을 시 INSERT
		--		INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
		--				,등록자, 시스템일자, 수정자, 수정일자)
		--		SELECT	보험사코드
		--				,증권번호
		--				,모집인사원코드 AS 사원코드
		--				,모집인사원코드 AS 수금사원코드
		--				,'4' AS 공유구분
		--				,100 AS 공유율
		--				,'1' AS 모집자구분
		--				,'장기신계약업로드' AS 비고
		--				,@등록사원코드 AS 등록자
		--				,GETDATE() AS 시스템일자
		--				,@등록사원코드 AS 수정자
		--				,GETDATE() AS 수정일자
		--		FROM	계약_일반계약업로드 AS A
		--		WHERE	NOT EXISTS (
		--								SELECT	'X'
		--								FROM	수수료공유자
		--								WHERE	보험사코드 = A.보험사코드
		--								AND		증권번호 = A.증권번호
		--								AND		모집자구분 = '1'
		--							)
        --        AND   	A.증권번호 <> ''
        --        AND		A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
        --        AND		A.보험사코드 = @보험사코드
		--		AND		ISNULL(A.모집인사원코드, '') <> ''
        --    END
	    --END
    END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
