-- =============================================
-- Author:		I.C,Kim
-- Create date: 2019.06.27
-- Description:	FP 입보 신청 업로드
-- drop PROCEDURE P_FPSuretyInsurance_fp입보신청_업로드
-- =============================================
/*
  
   P_FPSuretyInsurance_fp입보신청_업로드 'i','20190601','002105','추호범','이행보증(정착지원)','2000000','20160601','20210731','100-000-201902771157','admin' 
   
  select *   
    -- delete
   from 사원_FP입보관리 where 사원코드 ='002105'

*/

CREATE PROCEDURE [dbo].[P_FPSuretyInsurance_fp입보신청_업로드] 
  @MOD					AS VARCHAR(1)
, @신청일자				AS VARCHAR(8)		
, @사원코드				AS VARCHAR(30)	 
, @사원명				AS VARCHAR(30)	 
, @가입방식				AS VARCHAR(100)	 
, @신청금액			    AS NUMERIC(18, 0)		-- 0: 신청금액
, @보험시작일			AS VARCHAR(8)		
, @보험종료일			AS VARCHAR(8)	 
, @증권번호                varchar(50)
, @등록사원코드         varchar(10)	
AS
BEGIN
	
	SET NOCOUNT ON; 
	
	declare @가입방식코드 varchar(10),
	        @MSG  varchar(200)
	 
    select @가입방식코드 = CD_CODE from SY_HRCODE where CL_CODE = 'IS85' and NM_CODE = @가입방식
	
	    if ( @가입방식코드 is null )  -- 가입방식이 매칭 안되면.....처리.
	    begin
	                 SET @MSG = ' 가입방식이 정의된 코드랑 매칭되지 않습니다.  가입방식을 정확하게 입력후 업로드 하세요 ! ';              
					 RAISERROR(@MSG,16,-1)
					 RETURN;
	    end
		 
		  

		BEGIN
					IF NOT EXISTS	(
										SELECT	'x'
										FROM	사원_FP입보관리
										WHERE	사원코드 =  @사원코드
										AND		가입방식 =  @가입방식코드
										and     증권번호 =  @증권번호 
										--and     isnull(보험종료일,'') in ('','99991231')	
										)

						INSERT INTO 사원_FP입보관리( 
									 신청일자  , 사원코드     , 사원명   , 소속지점코드 , 주민번호 
									, 가입방식 , 신청가입금액 , 가입금액 , 증권번호 , 보험시작일	, 보험종료일
									, 심사상태 , 비고1							 
									, 등록자ID , 등록일자     , 수정자ID , 수정일자
							)
						 select   @신청일자, 사원코드, 사원명, 지점, 주민번호
						        , @가입방식코드 ,@신청금액 ,@신청금액 ,	@증권번호,	isnull(@보험시작일,@신청일자),isnull(@보험종료일,'99991231') 
								, 'S02' ,'업로드'
								, @등록사원코드,	getdate(),	@등록사원코드,	getdate()
						   from 사원마스터v 
						   where 사원코드 = @사원코드 	
			 

					ELSE   -- 기존 동일 자료 있으면, 수정반영...
					BEGIN

						UPDATE	사원_FP입보관리
						   SET	  주민번호			= b.주민번호
						        , 사원명            = b.사원명 
								, 소속지점코드      = b.지점   
								, 신청가입금액		= @신청금액	 
								, 가입금액		    = @신청금액	 
								, 증권번호			= @증권번호 
								, 보험시작일		= @보험시작일	
								, 보험종료일		= @보험종료일	 
                                , 비고1             = '업로드'
								, 수정자ID			= @등록사원코드
								, 수정일자			= GETDATE()
                        from 사원_FP입보관리 a
						  inner join 사원마스터v b on a.사원코드 = b.사원코드 
						 WHERE	 a.사원코드			= @사원코드
						 AND	가입방식			= @가입방식코드
						 and     증권번호 =  @증권번호 
						 --and     isnull(보험종료일,'') in ('','99991231')	
 

			END 
	END
END

