
 -- 신전산 MegaNet 반영 완료

CREATE procedure [dbo].[P_수수료적립_사원]
	@적립일자	varchar(10) = '',
	@사원코드	varchar(10) = '',
	@적립구분	varchar(10) = '',
	@세전총액	int = 0,
	@대상금액	int = 0,
	@적립액		int = 0,
	@등록자		varchar(10)  ='',
	@비고		varchar(200) = '',
    @본부코드   varchar(10)  = ''

as
begin
    set @본부코드 = case when isnull(@본부코드,'') in ('','null','00000','0000000000') then '' else @본부코드 end

    if @본부코드 = ''
    begin
        raiserror('설정된 본부코드가 없어 저장할 수 없습니다.', 16, 1, '', '', '')
        return
    end

    update  수수료적립 
    set     금액   = @적립액,
            비고   = @비고,
            등록자 = @등록자
    where   적립일자 = @적립일자
    and     사원코드 = @사원코드
    and     적립구분 = @적립구분

    if @@ROWCOUNT = 0
    begin
        insert 수수료적립
        (적립일자, 사원코드, 적립구분, 본부코드, 세전지급총액, 적립대상금액, 금액, 재지급일, 비고, 등록자)
        values(@적립일자, @사원코드, @적립구분, @본부코드, @세전총액, @대상금액, @적립액, '', @비고, @등록자)
    end
end