
 

-- =============================================
-- Author:		 
-- Create date: 2016.02.29
-- Description:	신계약 장기건 업로드
-- 변경사항:	2016.12.01 KDB생명 증번 13자리 설정 BSPARK

-- select * from 계약_신계약_업로드 where 업로드구분 = '신계약'
-- delete from 계약_장기신계약업로드 where 작업일자 like '201603%' and 업로드구분 = '신계약'
-- exec P_ContractUpload_장기신계약 'jisaD', '20170904', '160695', 'ISR101'
-- exec P_ContractUpload_장기신계약 'i', NULL, 'ADMIN', 'ISR121', NULL, '7450001941', 'GKX63', 79555000, 1034215, NULL, NULL, '20190213', '전*숙', '전*숙', '무) 달러 평생소득 변액연금', '일시납', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '정상'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_신계약_업로드_테스트_20230403](
	 @구분					VARCHAR(10)		= 'i'
	,@작업일자				VARCHAR(8)		= ''
	,@신계약_업적년월       varchar(6)      = ''
	              
	,@등록사원코드			VARCHAR(10)		= ''
	,@보험사코드			VARCHAR(15)		= ''
	,@접수상태				VARCHAR(10)		= ''

	,@증권번호				VARCHAR(50)		= ''
	,@모집_사용인			VARCHAR(50)		= ''
	,@수금_사용인			VARCHAR(50)		= ''
	,@최종회차              varchar(50)     = ''
	,@최종월도              varchar(10)     = ''
	,@최종납입일            varchar(10)     = ''
	,@계약상태              VARCHAR(50)		= ''
	,@계약일자              VARCHAR(50)		= ''
	,@계약자                VARCHAR(80)		= ''
	,@피보험자              VARCHAR(80)		= ''
	,@보험사상품코드        VARCHAR(30)		= ''
	,@상품명                VARCHAR(150)	= '' 
	,@납입보험료			NUMERIC(18, 0)	= 0 
	,@환산보험료    		NUMERIC(18, 0)	= 0 
	,@납입방법              VARCHAR(50)		= ''
	,@납입기간              VARCHAR(50)		= ''
	,@수금방법              VARCHAR(50)		= ''
	,@이체일자				VARCHAR(10)		= ''  
	,@소멸일자              varchar(10)      = ''
	,@생년월일              varchar(10)     = ''
	,@환산2차보험료    		NUMERIC(18, 0)	= 0 
	,@환산3차보험료    		NUMERIC(18, 0)	= 0 
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@접수상태		= (CASE WHEN ISNULL(@접수상태, '') = '' THEN '접수' ELSE @접수상태 END)
	 
	-- 보험사별로 증번 처리 기준 설정
	SET	@증권번호		= (CASE	WHEN @보험사코드 = 'ISR201'
								THEN
									-- KB손보는 뒤 끝 3자리가 암호화되어 오므로, 복호화 처리
									DBO.F_증번_복호화(@보험사코드, @증권번호)

								WHEN (@보험사코드 = 'ISR114' AND  @증권번호 not like '%[A-z]%')  -- 라이나생명..
								 THEN
								       convert(varchar(30),convert(bigint,@증권번호)) -- 숫자민 있는 경우

								ELSE
									@증권번호
								END)
 

	SET @납입보험료		= ISNULL(@납입보험료, 0) 
	SET @환산보험료		= ISNULL(@환산보험료, 0) 
	SET @계약자		    = RTRIM(LTRIM(@계약자))
	SET @피보험자		= RTRIM(LTRIM(@피보험자)) 
	SET @보험사상품코드 = ISNULL(@보험사상품코드, '')
	SET @상품명			= Replace(RTRIM(LTRIM(@상품명)),' ','')
	SET @계약일자		= REPLACE(@계약일자, '-', '')
	SET @계약일자		= REPLACE(@계약일자, '/', '')
	SET @계약일자		= REPLACE(@계약일자, '.', '')
	SET @계약일자		= LEFT(@계약일자, 8)
	
	SET @소멸일자		= REPLACE(@소멸일자, '-', '')
	SET @소멸일자		= REPLACE(@소멸일자, '/', '')
	SET @소멸일자		= REPLACE(@소멸일자, '.', '')
	SET @소멸일자		= LEFT(@소멸일자, 8)
	
	SET @최종납입일		= REPLACE(@최종납입일, '-', '')
	SET @최종납입일		= REPLACE(@최종납입일, '/', '')
	SET @최종납입일		= REPLACE(@최종납입일, '.', '')
	SET @최종납입일		= LEFT(@최종납입일, 8)

	SET @최종월도		= REPLACE(@최종월도, '-', '')
	SET @최종월도		= REPLACE(@최종월도, '/', '')
	SET @최종월도		= REPLACE(@최종월도, '.', '')
	SET @최종월도		= LEFT(@최종월도, 6)

	SET @모집_사용인    = isnull(@모집_사용인, @수금_사용인) 
	SET @수금_사용인    = isnull(@수금_사용인, @모집_사용인) 

	if isnull(@최종회차,'') = '' set @최종회차 ='1'
	if isnull(@최종월도,'') = '' set @최종월도 = left(@계약일자,6)
	if ( @최종납입일 = '')  set @최종납입일 = @계약일자 
	/*
	IF @보험사코드 = 'ISR103'
	BEGIN
		-- 동양생명은 모바일계약의 값이 "신계약(모바일)"이면 모바일 계약으로 구분함
		SET @모바일계약	= (CASE WHEN @모바일계약 = '신계약(모바일)' THEN 'Y' ELSE 'N' END)
	END
	ELSE
	BEGIN
		SET @모바일계약	= (CASE WHEN ISNULL(@모바일계약, '') = '' THEN 'N' ELSE 'Y' END)
	END
	*/


	IF @구분 = 'd'
	BEGIN
	   
	   -- 1. 업로드 자료 삭제 : 업로드 이력...
	    delete 신계약마스터_업로드 
		 from 신계약마스터_업로드
		 where 작업일자   = @작업일자 
		   and 보험사코드 = @보험사코드 
		   AND 접수상태   = @접수상태

	   -- 2. 당월 신계약건 삭제.
		DELETE	A
		FROM	신계약마스터 AS A
		WHERE	보험사코드 = @보험사코드
		AND		계약일자 LIKE LEFT(@신계약_업적년월, 6) + '%'   --- 해당월것 삭제..
		AND		접수상태 = @접수상태

	END -- END OF IF @구분 = 'd'
 /*
	if @구분 = 'i'
	   
			          insert into 신계약마스터_업로드(작업일자, 보험사코드, 증권번호, 접수상태,계약일자,신계약여부,등록사원코드 )
					  select @작업일자, @보험사코드, @증권번호, @접수상태, @계약일자, 
					         case when left(@계약일자,6) = @신계약_업적년월 then 'Y' else 'N' end 신계약여부,
							 @등록사원코드
 */
	IF @구분 = 'i'
	BEGIN
		
		SET @계약상태 = IIF(@계약상태 = '해지' AND @보험사코드 = 'ISR209', '실효', @계약상태) -- 롯데손보
		-- KB손보, DB손보, MG손보, AIG손보, 메리츠화재, 현대해상, 흥국화재, 삼성화재, 하나손보, 농협손보
		SET @계약상태 = IIF(@계약상태 = '해지'
		                    AND
							(@보험사코드 IN ('ISR201','ISR202','ISR203','ISR204','ISR205','ISR207','ISR208','ISR210','ISR211','ISR212'))
							, '해약'
							, @계약상태
						)
		
		
	  -- select * from 신계약마스터 where 보험사코드 ='ISR101' and 계약일자 like '202009%' 

		IF ISNULL(@증권번호, '') <> ''
		BEGIN 
		     		IF not EXISTS (
							SELECT	1
							FROM	신계약마스터
							WHERE	보험사코드 = @보험사코드
							AND		증권번호 = @증권번호
							AND		접수상태 = @접수상태
						)
					BEGIN 
					                     
							-- 신계약등록
							INSERT INTO 신계약마스터(
								 보험사코드, 증권번호, 접수상태, 모집인사용인코드, 수금인사용인코드
								,원보험료, 실납입보험료  
								, 환산P_1차년도
								, 환산P_2차년도
								, 환산P_3차년도
								,계약일자, 계약자명, 주피보험자,보험사상품코드,상품명, 납입방법,수금방법
								,계약자주민번호 
								,이체일, 계약상태_원수사, 납입기간  
								,최종회차, 최종월도, 최종납입일
								,소멸일자 ,작업일자
								,등록사원코드, 수정사원코드
							) VALUES (  
								 @보험사코드
								,@증권번호
								,@접수상태
								,@모집_사용인 , @수금_사용인
								,@납입보험료
								,@납입보험료 
								,@환산보험료
								,@환산2차보험료
								,@환산3차보험료
								,@계약일자
								,@계약자
								,@피보험자
								,@보험사상품코드
								,@상품명
								,@납입방법 
								,@수금방법 
								,@생년월일
								,@이체일자
								,@계약상태
								,@납입기간 
								,@최종회차
								,@최종월도
								,@최종납입일 	  
								,@소멸일자 
								,@작업일자
								,@등록사원코드
								,@등록사원코드
							)

						  insert into 신계약마스터_업로드(작업일자, 보험사코드, 증권번호, 접수상태,계약일자,신계약여부,등록사원코드 )
						  select @작업일자, @보험사코드, @증권번호, @접수상태, @계약일자, 
								 case when left(@계약일자,6) = @신계약_업적년월 then 'Y' else 'N' end 신계약여부,
								 @등록사원코드
					END 

		END -- END OF IF ISNULL(@증권번호, '') <> ''
	END -- END OF IF @구분 = 'i'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
/*
  drop table 신계약마스터_업로드

  create table 신계약마스터_업로드(
    작업일자      varchar(8)  not null,
	보험사코드    varchar(10) not null,
	증권번호      varchar(10) not null,
	접수상태      varchar(10) not null,
	계약일자      varchar(8)  null,
	신계약여부    varchar(1)  null  default 'N',  -- 'Y' 신계약임 / N:과거계약. 
	계약반영여부  varchar(1)  null,
    등록사원코드  varchar(10) not null,
	등록일자      datetime    not null default getdate(),
	primary key(작업일자, 보험사코드, 증권번호, 접수상태)
  )
  */
