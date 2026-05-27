

-- 구 vfc -> 신 vfc 이관 2021.03.08 완료
-- select * from 지급_오버라이드조직_메가에프
/*************************************************************************************************
--1.화면명 : 수수료 > 수수료규정 > 사원별오버라이드조직등록_시점별(PayJungSanExcptJigubF.xfdl)
--2.업적년월에 따라 시점별로 사원별오버라이드조직 조회/저장

   1.Author: 정경윤
   2.Create date: 2017.11.15
   3.Description:	
   -- select * from 지급_오버라이드조직_메가에프
-- EXEC P_사원별오버라이드조직등록_등록_메가에프 'AllD', '', '202108', '0000000017', '0000000059', '0000000267', '', ''
-- EXEC P_사원별오버라이드조직등록_등록_메가에프 'AllD', '', '202108', '0000000017', '', '', '', ''
**************************************************************************************************/
CREATE PROCEDURE [dbo].[P_사원별오버라이드조직등록_등록_메가에프] (
	 @구분					VARCHAR(20)	= 'I'
    ,@일련번호				BIGINT		= 0
	,@업적년월				VARCHAR(10)	=''
	,@사업단코드				VARCHAR(10)	=''
	,@본부코드				VARCHAR(10)	=''
	,@지점코드				VARCHAR(10)	=''
	,@센터코드				VARCHAR(10)	=''
	,@사원코드				VARCHAR(20)	=''
	,@계약시작년월			VARCHAR(8)	=''
	,@계약종료년월			VARCHAR(8)	=''
	,@장기관리자코드1		VARCHAR(20)	=''	
	,@장기관리자율1			VARCHAR(50)	=''
	,@장기관리자코드2		VARCHAR(20)	=''	
	,@장기관리자율2			VARCHAR(50)	=''
	,@장기관리자코드3		VARCHAR(20)	=''	
	,@장기관리자율3			VARCHAR(50)	=''
	,@장기관리자코드4		VARCHAR(20)	=''	
	,@장기관리자율4			VARCHAR(50)	=''
	,@장기관리자코드5		VARCHAR(20)	=''	
	,@장기관리자율5			VARCHAR(50)	=''
	,@일반관리자코드1		VARCHAR(20)	=''	  --일반1
	,@일반관리자율1			VARCHAR(50)	=''
	,@자동차관리자코드1		VARCHAR(20)	=''	 --자동차1
	,@자동차관리자율1		VARCHAR(50)	=''
	,@유치자코드1			VARCHAR(20)	=''	 --유치자1
	,@유치자율1				VARCHAR(50)	=''
	,@자동차추가관리자코드1	VARCHAR(20)	=''	 --자동차추가1
	,@자동차추가관리자율1	VARCHAR(50)	=''
	,@자동차추가관리자코드2	VARCHAR(20)	=''	 --자동차추가2
	,@자동차추가관리자율2	VARCHAR(50)	=''
	,@등록사원코드			VARCHAR(20)	=''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	DECLARE	@n지급율1       NUMERIC(10, 3)	= 0,
	        @n지급율2       NUMERIC(10, 3)	= 0,
			@n지급율3		NUMERIC(10, 3)	= 0, 
			@n지급율4		NUMERIC(10, 3)	= 0, 
			@n지급율5		NUMERIC(10, 3)	= 0, 
			@n지급율6		NUMERIC(10, 3)	= 0,
			@n지급율7		NUMERIC(10, 3)	= 0,
			@n유치자지급율  NUMERIC(10, 3)	= 0,
			@n지급율9		NUMERIC(10, 3)	= 0,
			@n지급율10		NUMERIC(10, 3)	= 0,
			@마감일자       VARCHAR(8) = '',
			@MSG            VARCHAR(100) = ''

    
    IF @구분 = 'D'
    BEGIN
	    DELETE FROM 지급_오버라이드조직_메가에프 WHERE SEQ = @일련번호;
        RETURN
    END

	 SELECT @n지급율1      = CASE WHEN @장기관리자율1		= '' THEN 0 ELSE CAST(@장기관리자율1        AS NUMERIC(10, 3)) END;
	 SELECT @n지급율2      = CASE WHEN @장기관리자율2		= '' THEN 0 ELSE CAST(@장기관리자율2        AS NUMERIC(10, 3)) END;
	 SELECT @n지급율3	   = CASE WHEN @장기관리자율3		= '' THEN 0 ELSE CAST(@장기관리자율3	    AS NUMERIC(10, 3)) END;
	 SELECT @n지급율4	   = CASE WHEN @장기관리자율4		= '' THEN 0 ELSE CAST(@장기관리자율4	    AS NUMERIC(10, 3)) END;
	 SELECT @n지급율5	   = CASE WHEN @장기관리자율5		= '' THEN 0 ELSE CAST(@장기관리자율5	    AS NUMERIC(10, 3)) END;
	 SELECT @n지급율6	   = CASE WHEN @일반관리자율1		= '' THEN 0 ELSE CAST(@일반관리자율1	    AS NUMERIC(10, 3)) END;
	 SELECT @n지급율7	   = CASE WHEN @자동차관리자율1		= '' THEN 0 ELSE CAST(@자동차관리자율1	    AS NUMERIC(10, 3)) END;
	 SELECT @n유치자지급율 = CASE WHEN @유치자율1			    = '' THEN 0 ELSE CAST(@유치자율1		    AS NUMERIC(10, 3)) END;
	 SELECT @n지급율9	   = CASE WHEN @자동차추가관리자율1	= '' THEN 0 ELSE CAST(@자동차추가관리자율1	AS NUMERIC(10, 3)) END;
	 SELECT @n지급율10	   = CASE WHEN @자동차추가관리자율2	= '' THEN 0 ELSE CAST(@자동차추가관리자율2	AS NUMERIC(10, 3)) END;
	

    --마감일자 = 업적년월 말일자
    SELECT @마감일자 = CONVERT(VARCHAR(8), DATEADD(DD,-1,DATEADD(MM,1,LEFT(@업적년월,6)+'01')),112);

	-- 시작일자 및 종료일자 셋팅(※ 계약 시작/종료년월 미입력시 업적년월 자동 반영)
	SELECT @계약시작년월 = LEFT(@업적년월, 6) + '01'	
	SELECT @계약종료년월 = CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, LEFT(@업적년월, 6) + '01')),112)


    --2.지급내역 존재여부 확인
	-----------------------------------------------------------------------------------------------------------//시작
	/*
    IF EXISTS(SELECT 'X' FROM 수수료집계_사원 (NOLOCK) WHERE LEFT(지급일자,6) = LEFT(@계약시작년월,6) AND 본부코드 = @사업단코드)
    BEGIN
        RAISERROR('지급내역이 존재하는 규정은 [수정/삭제]할 수 없습니다.',16, 1, '', '', '')
        RETURN
    END -- END OF IF:수수료집계_사원 체크
	*/
	-----------------------------------------------------------------------------------------------------------//끝


IF(@구분 = 'I') -- 특정사원
BEGIN

	IF NOT EXISTS(SELECT 'X' FROM 지급_오버라이드조직_메가에프 (NOLOCK) WHERE SEQ = @일련번호)
		BEGIN
		      --1.중복 저장 할 수 있으므로 기존 자료 조회			
	          IF EXISTS(SELECT 'X' FROM 지급_오버라이드조직_메가에프 (NOLOCK) WHERE 사원코드 = @사원코드 AND @계약시작년월 BETWEEN 시작일자 AND 종료일자)
			  BEGIN
			        SET @MSG = '사원코드 [ '+@사원코드+ ' ]'+ ' 계약시작년월 [ '+@계약시작년월+' ]'+' 규정이 존재합니다. 등록 불가!';
			        RAISERROR(@MSG,16, 1, '', '', '')
                    RETURN
			  END

			 --2.기존 자료가 없으면 저장
			 INSERT INTO 지급_오버라이드조직_메가에프
				        (본부코드 ,지사코드 ,지점코드 ,센터코드 ,사원코드,시작일자,종료일자
				        ,장기관리자코드1,장기관리자코드2,장기관리자코드3,장기관리자코드4,장기관리자코드5
						,일반관리자코드1,자동차관리자코드1,유치자코드1,자동차추가관리자코드1,자동차추가관리자코드2
				        ,장기관리자율1,장기관리자율2,장기관리자율3,장기관리자율4,장기관리자율5
						,일반관리자율1,자동차관리자율1,유치자율1,자동차추가관리자율1,자동차추가관리자율2
						,비고,등록자,시스템일자)
	     	 VALUES (@사업단코드 ,@본부코드 ,@지점코드 ,@센터코드 ,@사원코드,@계약시작년월,@계약종료년월
				    ,@장기관리자코드1,@장기관리자코드2,@장기관리자코드3,@장기관리자코드4,@장기관리자코드5
					,@일반관리자코드1,@자동차관리자코드1,@유치자코드1,@자동차추가관리자코드1,@자동차추가관리자코드2
				    ,@n지급율1,@n지급율2,@n지급율3,@n지급율4,@n지급율5
					,@n지급율6,@n지급율7,@n유치자지급율,@n지급율9,@n지급율10
					,'등록',@등록사원코드,GETDATE())
       END
	ELSE
		BEGIN
	     	UPDATE 지급_오버라이드조직_메가에프 
			   SET 시작일자				  = @계약시작년월 
			      ,종료일자				  = @계약종료년월 
				  ,장기관리자코드1		  = @장기관리자코드1
				  ,장기관리자율1		  = @n지급율1		
				  ,장기관리자코드2		  = @장기관리자코드2
				  ,장기관리자율2		  = @n지급율2		
				  ,장기관리자코드3		  = @장기관리자코드3
				  ,장기관리자율3		  = @n지급율3		
				  ,장기관리자코드4		  = @장기관리자코드4
				  ,장기관리자율4		  = @n지급율4		
				  ,장기관리자코드5		  = @장기관리자코드5
				  ,장기관리자율5		  = @n지급율5
				  ,일반관리자코드1		  = @일반관리자코드1 --일반
				  ,일반관리자율1		  = @n지급율6
				  ,자동차관리자코드1	  = @자동차관리자코드1  --자동차
				  ,자동차관리자율1		  = @n지급율7	
				  ,유치자코드1			  = @유치자코드1	
				  ,유치자율1			  = @n유치자지급율
				  ,자동차추가관리자코드1  = @자동차추가관리자코드1  --자동차추가1
				  ,자동차추가관리자율1	  = @n지급율9	
				  ,자동차추가관리자코드2  = @자동차추가관리자코드2  --자동차추가2
				  ,자동차추가관리자율2	  = @n지급율10
				  ,수정자		= @등록사원코드
				  ,수정일자		= GETDATE()
			WHERE SEQ = @일련번호
        END		

	END 

	IF(@구분 in( 'D','AllD'))
	BEGIN
		IF @구분 = 'D'
		BEGIN 
			DELETE FROM 지급_오버라이드조직_메가에프 WHERE SEQ = @일련번호;
		END
		IF @구분='AllD'
		BEGIN 
			DELETE	A 
			FROM	지급_오버라이드조직_메가에프 AS A 
			WHERE	A.시작일자 = LEFT(@업적년월,6)+'01'
			AND		A.본부코드 LIKE @사업단코드 + '%'
			AND		A.지사코드 LIKE @본부코드 + '%'
			AND		A.지점코드 LIKE @지점코드 + '%'
			AND		A.센터코드 LIKE @센터코드 + '%'
		END
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
