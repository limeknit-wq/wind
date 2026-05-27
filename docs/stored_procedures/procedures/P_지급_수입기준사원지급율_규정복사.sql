-- 신전산 MegaNet 반영 완료 
-- ==================================================
-- Author:		임준용
-- Create date: 2016-04-10
-- Description:	수수료 지급기준 규정 복사

-- exec P_지급_수입기준사원지급율_규정복사 'M240006' ,'M240141' ,'130001'
-- ==================================================
CREATE PROCEDURE [dbo].[P_지급_수입기준사원지급율_규정복사]
     @기준사원코드   varchar(9) = '' -- 복사할 기준
    ,@대상사원코드   varchar(9) = '' -- 복사될 대상
	,@시작일자		 varchar(10) = ''
	,@종료일자		 varchar(10) = ''
    ,@등록자         varchar(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
         @현재일자 varchar(8) -- 시스템상의 현재일자
        ,@END_DATE varchar(8) = ''
        ,@CHK_COUNT int = 0
		,@n시작일자	varchar(10)
		,@n종료일자	varchar(10)

    IF @시작일자 = 'null' SET @시작일자 = '';
	IF @종료일자 = 'null' SET @종료일자 = '';

    -- 현재일자 설정
    select @현재일자 = convert(varchar(8), getdate(), 112)

    -- 1. 규정 유무 검사
    select  @CHK_COUNT = count(*)
    from    지급_수입기준사원지급율 (NOLOCK)
    where   사원코드 = @기준사원코드
    and     @현재일자 between 시작일자 and 종료일자
    
    if @CHK_COUNT = 0
    begin 
        Raiserror('복사할 규정이 존재하지 않습니다.',16, 1, '', '', '')
        RETURN
    end -- End of if : 규정 유무 검사

	if @시작일자 = ''
	begin
		select   @n시작일자 = 시작일자
				,@n종료일자 = 종료일자
		from    지급_수입기준사원지급율 (NOLOCK)
		where   사원코드 = @기준사원코드
		and     @현재일자 between 시작일자 and 종료일자
	end 
	else begin
		select @n시작일자 = @시작일자
		select @n종료일자 = case when @종료일자 = '' then '99991231' else @종료일자 end
	end -- end of if~else

    -- 2. 기존 동일한 데이터가 존재하는 경우 삭제 -----------------------------------------------
    delete a
    from (
             select  사원코드 ,시작일자 ,종료일자 ,보험사코드 ,보험사구분 ,상품보종
             from    지급_수입기준사원지급율
             where   사원코드 = @대상사원코드
            ) a
           ,(
             select  사원코드 ,시작일자 ,종료일자 ,보험사코드 ,보험사구분 ,상품보종
             from    지급_수입기준사원지급율
             where   사원코드 = @기준사원코드
            ) b
    where   a.사원코드 = @대상사원코드
    and     a.시작일자 = b.시작일자
    and     a.종료일자 = b.종료일자
    and     a.보험사코드 = b.보험사코드
    and     a.보험사구분 = b.보험사구분
    and     a.상품보종 = b.상품보종
    
    -- 3. 규정 등록
    insert into 지급_수입기준사원지급율(
				사원코드 ,시작일자 ,종료일자 ,보험사코드 ,보험사구분 ,선지급개월 ,상품보종 ,초회지급율 ,유지지급율 ,일반지급율 ,자동차지급율 ,수금지급율, 등록자
	)
    select  @대상사원코드 as 사원코드 ,@n시작일자 ,@n종료일자 ,a.보험사코드 ,a.보험사구분 ,a.선지급개월 ,a.상품보종 ,a.초회지급율 ,a.유지지급율 ,a.일반지급율 
			,a.자동차지급율 ,a.수금지급율 ,@등록자 as 등록자
    from    지급_수입기준사원지급율 a (NOLOCK)
    where   a.사원코드 = @기준사원코드
    and     @현재일자 between 시작일자 and 종료일자

END
