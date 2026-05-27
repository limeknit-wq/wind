
-- 신전산 MegaNet 반영 완료 

/********************************************************************
   1.Author: 정경윤
   2.Create date: 2018.02.21
   3.Description:	
  
   --	현재 미래라이프(0000008)만 사용
	select * from 지급_오버라이드조직_공통
--exec P_지급_오버라이드조직_공통_기초저장  'Basic' ,'' ,'0000008' ,'0001234' ,'0000855' ,'전체' ,'' ,'' ,'전체' ,'' ,'20180301' ,'99991231' ,'M610558' ,'33' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'adm1n'
********************************************************************/
CREATE PROCEDURE [dbo].[P_지급_오버라이드조직_공통_기초저장_백업_20201118]
(	
	 @구분				VARCHAR(20)	= 'I'
    ,@일련번호			BIGINT		= 0
	,@본부코드			VARCHAR(10)	=''
	,@지사코드			VARCHAR(10)	=''
	,@지점코드			VARCHAR(10)	=''
	,@팀코드			VARCHAR(10)	=''
	,@사원코드			VARCHAR(20)	=''
	,@보험사코드		VARCHAR(15)	=''
	,@보험사구분		VARCHAR(10)	=''
	,@보종				VARCHAR(50)	=''
	,@시작일자			VARCHAR(10)	=''
	,@종료일자			VARCHAR(10)	=''
	,@관리자코드1		VARCHAR(20)	=''	
	,@지급율1_1차년		VARCHAR(50)	=''
	,@관리자코드2		VARCHAR(20)	=''	
	,@지급율2_1차년		VARCHAR(50)	=''
	,@관리자코드3		VARCHAR(20)	=''	
	,@지급율3_1차년		VARCHAR(50)	=''
	,@관리자코드4		VARCHAR(20)	=''	
	,@지급율4_1차년		VARCHAR(50)	=''
	,@관리자코드5		VARCHAR(20)	=''	
	,@지급율5_1차년		VARCHAR(50)	=''
	,@관리자코드6		VARCHAR(20)	=''	
	,@지급율6_1차년		VARCHAR(50)	=''
	,@등록사원코드		VARCHAR(20)	=''
	
)

AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE	@nMSG			VARCHAR(500),
			@n지급율1_1차년	NUMERIC(10, 3)	= 0,
	        @n지급율2_1차년	NUMERIC(10, 3)	= 0,
			@n지급율3_1차년	NUMERIC(10, 3)	= 0, 
			@n지급율4_1차년	NUMERIC(10, 3)	= 0, 
			@n지급율5_1차년	NUMERIC(10, 3)	= 0,
			@n지급율6_1차년	NUMERIC(10, 3)	= 0,
			@n종료일자	varchar(10) = '',
			@n시작일자	varchar(10) = ''

	SET @n종료일자 = CONVERT(NVARCHAR, DATEADD(DD,   -1, @시작일자), 112);

	 --코드가 전체인 경우 셋팅
	SELECT @지사코드 = CASE WHEN @지사코드 IN ('00000','전체') THEN '' ELSE @지사코드 END
    SELECT @지점코드 = CASE WHEN @지점코드 IN ('00000','전체') THEN '' ELSE @지점코드 END
	SELECT @팀코드	 = CASE WHEN @팀코드 IN ('00000','전체') THEN '' ELSE @팀코드 END
	 	
	SELECT @n지급율1_1차년 = CASE WHEN @지급율1_1차년 = '' THEN 0 ELSE CAST(@지급율1_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율2_1차년 = CASE WHEN @지급율2_1차년 = '' THEN 0 ELSE CAST(@지급율2_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율3_1차년 = CASE WHEN @지급율3_1차년 = '' THEN 0 ELSE CAST(@지급율3_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율4_1차년 = CASE WHEN @지급율4_1차년 = '' THEN 0 ELSE CAST(@지급율4_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율5_1차년 = CASE WHEN @지급율5_1차년 = '' THEN 0 ELSE CAST(@지급율5_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율6_1차년 = CASE WHEN @지급율6_1차년 = '' THEN 0 ELSE CAST(@지급율6_1차년 AS NUMERIC(10, 3)) END;

	
	SELECT @보종 = CASE WHEN @보종 IN ('null') THEN '' ELSE @보종 END;
	
	IF @보험사구분 <> ''
	BEGIN
		SET @보험사구분  = CASE WHEN @보험사구분 = 'L' THEN '생보'
								WHEN @보험사구분 = 'N' THEN '손보'
								ELSE ''
						   END;
	END

	--지급내역 CHECK 
    IF EXISTS(	SELECT 'X' 
				FROM	수수료상세_사원 
				WHERE	사원코드 = @사원코드 
				AND		LEFT(업적년월,6) > LEFT(@종료일자,6)) 
	BEGIN      
		 set @nMSG = '지급내역이 존재하여 수정/삭제가 불가합니다. 사원코드:'+@사원코드
		 RAISERROR(@nMSG,16, 1, '', '', '');
         RETURN
    END -- END OF 지급내역 CHECK 

	--지급내역 CHECK 
    IF EXISTS(	SELECT 'X' 
				FROM	수수료상세_사원 
				WHERE	사원코드 = @사원코드 
				AND		LEFT(업적년월,6) < LEFT(@시작일자,6)) 
	BEGIN      
		 set @nMSG = '지급내역이 존재하여 수정/삭제가 불가합니다. 사원코드:'+@사원코드
		 RAISERROR(@nMSG,16, 1, '', '', '');
         RETURN
    END -- END OF 지급내역 CHECK 
	
	IF @구분 = 'Basic' --기초설정 
	
	-- 기초데이터 설정
		SELECT  사원코드, 사업단 본부코드, 본부 지사코드, 지점 지점코드, 센터 팀코드
		INTO	#사원데이터 
		FROM	사원마스터V (NOLOCK)
		WHERE	사업단 = @본부코드


		IF @지사코드 <>''
			DELETE FROM #사원데이터 WHERE 지사코드 <> @지사코드
			
		IF @지점코드 <> ''
			DELETE FROM #사원데이터 WHERE 지점코드 <> @지점코드
			
		IF @팀코드 <>''
			DELETE FROM #사원데이터 WHERE 팀코드 <> @팀코드
		
		--기존데이터 있을시, 종료일자 업데이트 후 
		--지급내역 존재여부 확인
		IF EXISTS (SELECT 'X' FROM 수수료상세_사원 (NOLOCK) WHERE LEFT(업적년월,6) > @n종료일자 AND 사원코드 = @사원코드)
		BEGIN
			DECLARE @MSG VARCHAR(100) = '';
			SET @MSG = @n종료일자 + ' 이후 지급건이 있어 변경할 수 없습니다.';
			RAISERROR(@MSG, 16, 1, '', '', '');
			RETURN
		END

		UPDATE  A
        SET     A.종료일자 = @n종료일자 --CONVERT(NVARCHAR, DATEADD(DD,   -1, @시작일자), 112) 
        FROM	지급_오버라이드조직_공통 AS A (NOLOCK)
        WHERE   A.사원코드	= @사원코드
		AND     A.보험사코드= @보험사코드
        AND		A.보종		= @보종
		AND     A.시작일자	= (
								SELECT	MAX(시작일자) 
								FROM	지급_오버라이드조직_공통 (NOLOCK)
                                WHERE	사원코드   = @사원코드
                                AND		보험사코드 = @보험사코드
                                AND		보종       = @보종
                                AND		시작일자 <= @시작일자
                              )
		
		INSERT INTO	지급_오버라이드조직_공통
					(본부코드 ,지사코드 ,지점코드 ,팀코드 ,사원코드,시작일자,종료일자
					,보험사코드, 보험사구분, 보종
					,관리자코드1 ,관리자코드2 ,관리자코드3 ,관리자코드4 ,관리자코드5 ,관리자코드6	
					,지급율1_1차년 ,지급율2_1차년 ,지급율3_1차년 ,지급율4_1차년 ,지급율5_1차년 ,지급율6_1차년 
					,입력구분, 등록자)
		SELECT		A.본부코드, A.지사코드 ,A.지점코드 ,A.팀코드 ,A.사원코드 ,@시작일자 ,@종료일자
					,@보험사코드, @보험사구분, @보종
					,@관리자코드1 ,@관리자코드2 ,@관리자코드3 ,@관리자코드4 ,@관리자코드5 ,@관리자코드6	
					,@n지급율1_1차년 ,@n지급율2_1차년 ,@n지급율3_1차년 ,@n지급율4_1차년 ,@n지급율5_1차년 ,@n지급율6_1차년
					,'기초입력' ,@등록사원코드
		FROM		#사원데이터 AS A (NOLOCK)
	 --끝 : Basic 

END

