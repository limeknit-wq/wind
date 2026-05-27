-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.05
-- Description:	선지급등록 및 상환등록 조회

-- exec P_LoanMasterPgm_선지급 'S','0000000001','','',0,'','','2017'
-- exec P_LoanMasterPgm_선지급_20171222 'S','0000000001',NULL,NULL,NULL,NULL,'' ,0,N'2017',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL

-- select * from Pay_지사공제선지급
-- select * from 지사공제_선지급상환등록_이자
--DEFAULT
-- DROP PROCEDURE P_LoanMasterPgm_선지급
-- =============================================
CREATE PROCEDURE [dbo].[P_LoanMasterPgm_선지급]
 @구분			AS NVARCHAR(2) = ''			-- i:입력 s:조회 d:삭제
,@점포코드		AS NVARCHAR(10) = ''
,@사원코드		AS NVARCHAR(10) = ''
,@지급일자		AS NVARCHAR(10) = ''
,@선지급금		AS NUMERIC(18, 0) = 0
,@세전세후		AS NVARCHAR(10) = ''
,@상태			AS NVARCHAR(10) = ''
,@최종상태		AS NVARCHAR(10)	=''
,@작업년도		AS NVARCHAR(10) = ''
,@선지급1월		AS NUMERIC(18, 0) = 0
,@선지급2월		AS NUMERIC(18, 0) = 0
,@선지급3월		AS NUMERIC(18, 0) = 0
,@선지급4월		AS NUMERIC(18, 0) = 0
,@선지급5월		AS NUMERIC(18, 0) = 0
,@선지급6월		AS NUMERIC(18, 0) = 0
,@선지급7월		AS NUMERIC(18, 0) = 0
,@선지급8월		AS NUMERIC(18, 0) = 0
,@선지급9월		AS NUMERIC(18, 0) = 0
,@선지급10월	AS NUMERIC(18, 0) = 0
,@선지급11월	AS NUMERIC(18, 0) = 0
,@선지급12월	AS NUMERIC(18, 0) = 0
,@남은금액		AS NUMERIC(18, 0) = 0
,@비고			AS NVARCHAR(200) = ''
,@등록사원코드  AS NVARCHAR(10) = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	
	IF @구분 = 'S'
	BEGIN
		create table #지사공제선지급(
		본부			nvarchar(10) DEFAULT '',
		본부명			nvarchar(50) DEFAULT '',		
		지사		    nvarchar(10) DEFAULT '',
		지사명			nvarchar(50) DEFAULT '',
		사원코드		nvarchar(10) DEFAULT '',
		사원명			nvarchar(50) DEFAULT '',
		지급일자		nvarchar(10) DEFAULT '',
		선지급금		varchar(50) DEFAULT '',
		세전세후		varchar(50) DEFAULT '',
		상태			nvarchar(10) DEFAULT '',
		최종상태		nvarchar(10) DEFAULT '',
		작업년도		nvarchar(10) DEFAULT '',
		선지급1월		numeric(18, 0) DEFAULT 0,
		선지급2월		numeric(18, 0) DEFAULT 0,
		선지급3월		numeric(18, 0) DEFAULT 0,
		선지급4월		numeric(18, 0) DEFAULT 0,
		선지급5월		numeric(18, 0) DEFAULT 0,
		선지급6월		numeric(18, 0) DEFAULT 0,
		선지급7월		numeric(18, 0) DEFAULT 0,
		선지급8월		numeric(18, 0) DEFAULT 0,
		선지급9월		numeric(18, 0) DEFAULT 0,
		선지급10월		numeric(18, 0) DEFAULT 0,
		선지급11월		numeric(18, 0) DEFAULT 0,
		선지급12월		numeric(18, 0) DEFAULT 0,
		남은금액		numeric(18, 0) DEFAULT 0,
		작업용남은금액	numeric(18, 0) DEFAULT 0,
		비고			nvarchar(200) DEFAULT ''
		)

		SELECT @상태 = ISNULL(@상태, '')

		SELECT A.사원코드, A.남은금액, A.작업년도
		INTO #남은금액
		FROM Pay_지사공제선지급 A (NOLOCK)
		WHERE A.작업년도 < @작업년도
		AND A.작업년도 = (SELECT MAX(작업년도) FROM Pay_지사공제선지급 (NOLOCK) WHERE 작업년도 < @작업년도 and 사원코드 = A.사원코드)

		SELECT A.사원코드, A.상태
		INTO #최종상태
		FROM Pay_지사공제선지급 A (NOLOCK)
		WHERE A.작업년도 >= @작업년도
		AND A.상태 = '1'
		
		INSERT INTO #지사공제선지급
		SELECT	B.본부 ,B.본부명 ,A.점포코드 AS 지사 ,B.지사명 
				,A.사원코드 ,B.사원명 ,지급일자 ,선지급금 ,세전세후 ,A.상태 ,ISNULL(D.상태,0) AS 최종상태, 작업년도 
				,ISNULL(선지급1월,0) AS 선지급1월 ,ISNULL(선지급2월,0) AS 선지급2월 ,ISNULL(선지급3월,0) AS 선지급3월 
				,ISNULL(선지급4월,0) AS 선지급4월 ,ISNULL(선지급5월,0) AS 선지급5월 ,ISNULL(선지급6월,0) AS 선지급6월
				,ISNULL(선지급7월,0) AS 선지급7월 ,ISNULL(선지급8월,0) AS 선지급8월 ,ISNULL(선지급9월,0) AS 선지급9월 
				,ISNULL(선지급10월,0) AS 선지급10월 ,ISNULL(선지급11월,0) AS 선지급11월 ,ISNULL(선지급12월,0) AS 선지급12월
				,ISNULL(남은금액,0) AS 남은금액 ,ISNULL(남은금액,0) AS 작업용남은금액  ,비고 
		FROM	Pay_지사공제선지급 AS A (NOLOCK)
				INNER JOIN 
						사원마스터V AS B (NOLOCK)
				ON		A.사원코드 = B.사원코드 
				INNER JOIN
						F_ORG_TopDown(@점포코드) AS C 
				ON      B.직상점포코드 = C.점포코드
				LEFT OUTER JOIN #최종상태 D ON A.사원코드 = D.사원코드

		WHERE	A.작업년도 = @작업년도
		AND		(CASE WHEN @상태 = '' THEN '1' ELSE A.상태	END)
		=		(CASE WHEN @상태 = '' THEN '1' ELSE @상태	END)
		
		INSERT INTO #지사공제선지급
		SELECT	B.본부 ,B.본부명 ,A.점포코드 AS 지사 ,B.지사명 
				,A.사원코드 ,B.사원명 ,지급일자 ,선지급금 ,세전세후 
				, CASE WHEN (SELECT 남은금액 FROM #남은금액 WHERE 사원코드 = A.사원코드) = 0 THEN 1 ELSE 0 END 상태 
				, CASE WHEN (SELECT 남은금액 FROM #남은금액 WHERE 사원코드 = A.사원코드) = 0 THEN 1 ELSE 0 END 최종상태
				,@작업년도 
				,0 ,0 ,0 ,0 ,0 ,0  
				,0 ,0 ,0 ,0 ,0 ,0 
				,(select 남은금액 from #남은금액 where 사원코드 = A.사원코드) 남은금액
				,(select 남은금액 from #남은금액 where 사원코드 = A.사원코드) 작업용남은금액
				,비고 
		FROM	Pay_지사공제선지급 AS A (NOLOCK)
		INNER JOIN 
				사원마스터V AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드 
		INNER JOIN
                F_ORG_TopDown(@점포코드) AS C 
        ON      B.직상점포코드 = C.점포코드
		WHERE	A.작업년도 < @작업년도
		AND     A.사원코드 NOT IN (SELECT 사원코드 FROM Pay_지사공제선지급 (NOLOCK) WHERE 작업년도 = @작업년도)
		AND     A.작업년도 = (SELECT 작업년도 FROM #남은금액 WHERE 사원코드 = A.사원코드)
		AND		(CASE WHEN @상태 = '' THEN '1' ELSE 상태	END)
		=		(CASE WHEN @상태 = '' THEN '1' ELSE @상태	END)

		IF @최종상태 = '0'
			DELETE A FROM #지사공제선지급 A WHERE 최종상태 = '1' --추가
		
		SELECT *
		FROM   #지사공제선지급
		
	END --END OF IF :S

	IF @구분 = 'I'
	BEGIN
		IF NOT EXISTS ( SELECT	1
						FROM	Pay_지사공제선지급
						WHERE	사원코드 = @사원코드 AND 작업년도 = @작업년도 
					   )
		
			INSERT INTO Pay_지사공제선지급 ( 
						점포코드 ,사원코드 ,지급일자 ,선지급금 ,세전세후 ,상태 ,작업년도 
						,선지급1월 ,선지급2월 ,선지급3월 ,선지급4월 ,선지급5월 ,선지급6월  
						,선지급7월 ,선지급8월 ,선지급9월 ,선지급10월 ,선지급11월 ,선지급12월 
						,남은금액  ,비고 ,등록사원코드, 등록일자, 수정사원코드, 수정일자
			) VALUES ( @점포코드 ,@사원코드 ,@지급일자 ,@선지급금 ,@세전세후 ,@상태 ,@작업년도 
						,@선지급1월 ,@선지급2월 ,@선지급3월 ,@선지급4월 ,@선지급5월 ,@선지급6월  
						,@선지급7월 ,@선지급8월 ,@선지급9월 ,@선지급10월 ,@선지급11월 ,@선지급12월 
						,ISNULL(@남은금액,0)  
						,@비고 ,@등록사원코드,GETDATE(),@등록사원코드,GETDATE())
		ELSE	
			UPDATE	 A
			SET		지급일자	  = @지급일자	
					,선지급금	  =	@선지급금	
					,세전세후	  =	@세전세후	
					,상태		  =	@상태		
					,선지급1월	  =	@선지급1월	
					,선지급2월	  =	@선지급2월	
					,선지급3월	  =	@선지급3월	
					,선지급4월	  =	@선지급4월	
					,선지급5월	  =	@선지급5월	
					,선지급6월	  =	@선지급6월	
					,선지급7월	  =	@선지급7월	
					,선지급8월	  =	@선지급8월	
					,선지급9월	  =	@선지급9월	
					,선지급10월	  =	@선지급10월	
					,선지급11월	  =	@선지급11월	
					,선지급12월	  =	@선지급12월	
					,남은금액	  =	@남은금액	
					,비고		  =	@비고		
					,수정사원코드 = @등록사원코드
					,수정일자	  = GETDATE()
			FROM	PAY_지사공제선지급	AS A
			WHERE	사원코드 = @사원코드
			AND		작업년도 = @작업년도 
		
	END --END OF IF :I

	IF @구분 = 'D'
	BEGIN
		DELETE A FROM PAY_지사공제선지급 AS A (NOLOCK) WHERE 사원코드 = @사원코드 AND 작업년도 = @작업년도
	END --END OF IF :D


END

