
/********************************************************************
   1.Author: 정경윤
   2.Create date: 2018.02.21
   3.Description:	
  
   --	현재 미래라이프(0000008)만 사용
	select * from 지급_오버라이드조직_공통

--exec P_지급_오버라이드조직_공통_저장  'I' ,'' ,'0000008' ,'0000028' ,'0000163' ,'0000863' ,'M610266' ,'' ,'' ,'' ,'20180301' ,'99991231' ,'M610143' ,'12.22' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'adm1n'
-- exec P_지급_오버라이드조직_공통_저장  'J' ,'' ,'0000001' ,'0000080' ,'0000558' ,'전체' ,'' ,'' ,'' ,'' ,'20180228' ,'99991231' ,'M240106' ,'11' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'adm1n'
********************************************************************/
create PROCEDURE [dbo].[P_지급_오버라이드조직_공통_저장_백업_20220218]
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
	,@엑셀여부			VARCHAR(2)  =''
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

	--보험사구분 설정(※2018.11.07 백성흠 추가)
	-------------------------------------------------------------------//시작
	IF @보험사코드 IN ('','00000','null','10000','20000')
	BEGIN
	     IF @보험사코드 IN ('','00000','null') 
		 BEGIN
			  SELECT @보험사구분 = '';      --전체:00000
		 END

		 IF (@보험사코드 = '10000' AND ISNULL(@보험사구분,'') = '')  SELECT @보험사구분 = '생보';  --생보전체:10000
		 IF (@보험사코드 = '20000' AND ISNULL(@보험사구분,'') = '')  SELECT @보험사구분 = '손보';  --손보전체:20000
	END
	ELSE
	BEGIN
		 SELECT @보험사구분 = CASE WHEN STR_RELATION2 = 'L' THEN '생보'
								   WHEN STR_RELATION2 = 'N' THEN '손보'
								   ELSE ''
							  END	 
		 FROM	SY_HRCODE (NOLOCK) WHERE CD_CODE = @보험사코드 AND CL_CODE = 'IS01';
	END
	-------------------------------------------------------------------//끝

	SELECT @보험사코드 = CASE WHEN @보험사코드 IN ('','00000','null','10000','20000') THEN '' ELSE @보험사코드 END; --보험사코드(전체:00000/생보전체:10000/손보전체:20000/보험사코드...)
	
	
	SELECT @n지급율1_1차년 = CASE WHEN @지급율1_1차년 = '' THEN 0 ELSE CAST(@지급율1_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율2_1차년 = CASE WHEN @지급율2_1차년 = '' THEN 0 ELSE CAST(@지급율2_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율3_1차년 = CASE WHEN @지급율3_1차년 = '' THEN 0 ELSE CAST(@지급율3_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율4_1차년 = CASE WHEN @지급율4_1차년 = '' THEN 0 ELSE CAST(@지급율4_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율5_1차년 = CASE WHEN @지급율5_1차년 = '' THEN 0 ELSE CAST(@지급율5_1차년 AS NUMERIC(10, 3)) END;
	SELECT @n지급율6_1차년 = CASE WHEN @지급율6_1차년 = '' THEN 0 ELSE CAST(@지급율6_1차년 AS NUMERIC(10, 3)) END;
	

	IF @구분 <> 'I'
	BEGIN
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
	END



	IF @구분 = 'I'
	BEGIN
		--지급내역 존재여부 확인
		--IF EXISTS (SELECT 'X' FROM 수수료상세_사원 (NOLOCK) WHERE LEFT(업적년월,6) > @n종료일자 AND 사원코드 = @사원코드)
		--BEGIN
		--	DECLARE @MSG VARCHAR(500) = '';
		--	SET @MSG = @n종료일자 + ' 이후 지급건이 있어 변경할 수 없습니다. 사원코드:'+@사원코드;
		--	RAISERROR(@MSG, 16, 1, '', '', '');
		--	RETURN;
		--END -- END OF IF : 수수료상세_사원 체크

		UPDATE	A
		SET		시작일자        = @시작일자 	 			
				,종료일자       = @종료일자 
				,보험사코드		= @보험사코드
				,보험사구분		= @보험사구분
				,보종			= @보종
	 			,관리자코드1	= @관리자코드1
	 			,지급율1_1차년	= @n지급율1_1차년	
	 			,관리자코드2	= @관리자코드2
	 			,지급율2_1차년	= @n지급율2_1차년		
	 			,관리자코드3	= @관리자코드3
	 			,지급율3_1차년	= @n지급율3_1차년		
	 			,관리자코드4	= @관리자코드4
	 			,지급율4_1차년	= @n지급율4_1차년		
	 			,관리자코드5	= @관리자코드5
	 			,지급율5_1차년	= @n지급율5_1차년		
	 			,관리자코드6	= @관리자코드6
	 			,지급율6_1차년	= @n지급율6_1차년		
	 			,수정자			= @등록사원코드
	 			,수정일자		= GETDATE()
	 	FROM	지급_오버라이드조직_공통 AS A (NOLOCK)
	 	WHERE	SEQ = @일련번호

		IF @@ROWCOUNT <= 0
		BEGIN
			UPDATE  A
			SET     A.종료일자 = @n종료일자
			FROM	지급_오버라이드조직_공통 AS A (NOLOCK)
			WHERE   A.사원코드	= @사원코드
			AND     A.본부코드  = @본부코드    --※사원이 본부별로 이동할 수 있으므로 조회 본부코드 반영해야 함
			AND     A.보험사코드= @보험사코드
			AND		A.보종		= @보종
			AND     A.시작일자  = (
									SELECT	MAX(시작일자) 
									FROM	지급_오버라이드조직_공통 (NOLOCK)
									WHERE	사원코드 = @사원코드
									AND     본부코드  = @본부코드    --※사원이 본부별로 이동할 수 있으므로 조회 본부코드 반영해야 함
									AND		보험사코드 = @보험사코드
									AND		보종   = @보종
									AND		시작일자 <= @시작일자
								  )
			
			SELECT	 @본부코드	= 사업단
					,@지사코드	= 본부
					,@지점코드	= 지점
					,@팀코드	= 센터
			FROM	사원마스터V (NOLOCK)
			WHERE	사원코드 = @사원코드
				
			--현재월+1개월 1일 로 데이터 생성
			INSERT INTO	지급_오버라이드조직_공통
						(본부코드 ,지사코드 ,지점코드 ,팀코드 ,사원코드,시작일자,종료일자
						,보험사코드, 보험사구분, 보종
						,관리자코드1 ,관리자코드2 ,관리자코드3 ,관리자코드4 ,관리자코드5 ,관리자코드6	
						,지급율1_1차년 ,지급율2_1차년 ,지급율3_1차년 ,지급율4_1차년 ,지급율5_1차년 ,지급율6_1차년 
						, 등록자
			) VALUES	( @본부코드 ,@지사코드 ,@지점코드 ,@팀코드 ,@사원코드,(LEFT(@시작일자,6)+'01'),@종료일자 
						  ,@보험사코드, @보험사구분, @보종
						  ,@관리자코드1 ,@관리자코드2 ,@관리자코드3 ,@관리자코드4 ,@관리자코드5 ,@관리자코드6	
						  ,@n지급율1_1차년,@n지급율2_1차년,@n지급율3_1차년,@n지급율4_1차년,@n지급율5_1차년,@n지급율6_1차년
						  ,@등록사원코드)
		END	
	

			
	END --END OF 구분 : 

	
	IF @구분 = 'D' --사원규정삭제
	BEGIN		
		DELETE A FROM 지급_오버라이드조직_공통 AS A (NOLOCK) WHERE SEQ = @일련번호; --사원규정삭제
	END -- END OF 구분:D

	IF @구분 = 'AllD' --전체삭제
	BEGIN		
		DELETE	A 
		FROM	지급_오버라이드조직_공통 AS A (NOLOCK) --수수료상세_사원/사원마스터V?
	    WHERE	A.본부코드  = @본부코드   --※사원이 본부별로 이동할 수 있으므로 조회 본부코드 반영해야 함
	    AND		A.지사코드 LIKE '%'+@지사코드+'%'
	    AND		A.지점코드 LIKE '%'+@지점코드+'%'
	    AND		A.팀코드   LIKE '%'+@팀코드+'%'    
	END -- END OF 구분:AllD

END

