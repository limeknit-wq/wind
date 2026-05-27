
-- 신전산 MegaNet 반영 완료

-- ==================================================
-- Author:		임준용
-- Create date: 2016-04-09
-- Description: 조직에 대한 수수료 지급기준 등록

-- exec P_지급_수입기준사원지급율_기초설정 '0000000001' ,'0000000080' ,'0000000558' ,'FC' ,'20160409' ,'00000' ,'생보' ,'10' ,'전체' ,'60' ,'60' ,'60' ,'60' ,'60' ,'130001'
-- ==================================================
CREATE PROCEDURE [dbo].[P_지급_수입기준사원지급율_기초설정]
	 @본부코드      varchar(10) = ''
    ,@지사코드      varchar(10) = ''
    ,@지점코드      varchar(10) = ''
    ,@직책코드        varchar(50) = ''
    ,@시작일자      varchar(10) = ''
    ,@보험사코드    varchar(20) = ''
    ,@보험사구분    varchar(20) = ''
    ,@선지급개월수  int = 0
    ,@상품보종      varchar(20) = ''
    ,@초회지급율    numeric(5,2) = 0
    ,@유지지급율    numeric(5,2) = 0
    ,@일반지급율    numeric(5,2) = 0
    ,@자동차지급율  numeric(5,2) = 0
    ,@수금지급율    numeric(5,2) = 0
    ,@등록자        varchar(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @LAST_DATE	varchar(8) = '99991231'
       ,@END_DATE	varchar(8) = ''
	   ,@현재일자	varchar(8)
       ,@CHK_COUNT  int = 0

	set @보험사코드 = case when @보험사코드 = '' then '00000' else @보험사코드 end
	set @보험사구분 = case when @보험사구분 = '' then '전체' else @보험사구분 end
	set @상품보종 = case when @상품보종 = '' then '전체' else @상품보종 end
	
    -- 코드가 전체인 경우
    select @지사코드 = case '0000000000' when @지사코드 then '' else @지사코드 end
    select @지점코드 = case '0000000000' when @지점코드 then '' else @지점코드 end

    -- 종료일자 설정
    select @END_DATE = convert(varchar(8), dateadd(dd, -1, convert(date, @시작일자)), 112)

	-- 현재일자
	select @현재일자 = convert(varchar(8),getdate(),112)

    -- 1. 시작일자 검사
    select  @CHK_COUNT = count(*)
    from    지급_수입기준사원지급율 as a
			inner join 사원마스터v as b (nolock) on a.사원코드 = b.사원코드
	where   a.시작일자 > @시작일자

	and		b.사업단 = @본부코드
	and		(CASE WHEN @지사코드 = '' THEN '1' ELSE b.본부    END)
	      = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드 END)
	
	and		(CASE WHEN @지점코드 = '' THEN '1' ELSE b.지점    END)
	      = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드 END)

	and		a.보험사코드 = @보험사코드
	and		a.보험사구분 = @보험사구분
	and		a.상품보종 = @상품보종
	and		b.직책코드 = @직책코드     --b.직책명 = @직급명
	
    if @CHK_COUNT > 0
    begin 
        Raiserror('시작일자는 기존에 등록된 규정의 시작일자 보다 적을 수 없습니다.',16, 1, '', '', '')
        RETURN
    end -- End of if : 시작일자 검사

    -- 1. 입력 조건에 있으면 삭제
	if exists(select	'X' 
			  from		지급_수입기준사원지급율 as a
						inner join 사원마스터v as b (nolock) on a.사원코드 = b.사원코드
			  where		a.시작일자 = @시작일자 
			  and		a.종료일자 = '99991231'
			
	          and		b.사업단 = @본부코드
	          and		(CASE WHEN @지사코드 = '' THEN '1' ELSE b.본부    END)
	                  = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드 END)
	          
	          and		(CASE WHEN @지점코드 = '' THEN '1' ELSE b.지점    END)
	                  = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드 END)

			  and		a.보험사코드 = @보험사코드
			  and		a.보험사구분 = @보험사구분
			  and		a.상품보종 = @상품보종
			  and		b.직책코드 = @직책코드)     --b.직책명 = @직급명)
	begin

	    delete  a
	    from    지급_수입기준사원지급율 a
				inner join 사원마스터v b (nolock) on a.사원코드 = b.사원코드
		where   a.시작일자 = @시작일자 
		and		a.종료일자 = '99991231'
		
	    and		b.사업단 = @본부코드
	    and		(CASE WHEN @지사코드 = '' THEN '1' ELSE b.본부    END)
	          = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드 END)
	   
	    and		(CASE WHEN @지점코드 = '' THEN '1' ELSE b.지점    END)
	          = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드 END)

		and     a.보험사코드 = @보험사코드
		and     a.보험사구분 = @보험사구분
		and     a.상품보종 = @상품보종
		and     b.직책코드 = @직책코드     --b.직책명 = @직급명

	end -- end of if
    
    -- 2. 이전 규정 종료일자 설정
    update	b
    set     b.종료일자 = @END_DATE
    from    지급_수입기준사원지급율 b 
			inner join 사원마스터v a (nolock) on a.사원코드 = b.사원코드
    where   @현재일자 between b.시작일자 and b.종료일자   

	and		a.사업단 = @본부코드
	and		(CASE WHEN @지사코드 = '' THEN '1' ELSE a.본부    END)
	      = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드 END)
	
	and		(CASE WHEN @지점코드 = '' THEN '1' ELSE a.지점    END)
	      = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드 END)

    and     b.보험사코드 = @보험사코드
    and     b.보험사구분 = @보험사구분
    and     b.상품보종 = @상품보종
    and     a.직책코드 = @직책코드     --a.직책명 = @직급명

	-- 3. 신규정 입력
    insert into 지급_수입기준사원지급율(사원코드,시작일자,종료일자,보험사코드,보험사구분,선지급개월,상품보종,초회지급율,유지지급율,일반지급율,자동차지급율,수금지급율,등록자)
    select  사원코드,@시작일자,'99991231',@보험사코드,@보험사구분,@선지급개월수,@상품보종,@초회지급율,@유지지급율,@일반지급율,@자동차지급율,@수금지급율,@등록자
	from    사원마스터V (nolock)
    where   사업단 = @본부코드
   
	and		(CASE WHEN @지사코드 = '' THEN '1' ELSE 본부    END)
	      = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드 END)
	
	and		(CASE WHEN @지점코드 = '' THEN '1' ELSE 지점    END)
	      = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드 END)

    and     직책코드 = @직책코드     --직책명 = @직급명
END
