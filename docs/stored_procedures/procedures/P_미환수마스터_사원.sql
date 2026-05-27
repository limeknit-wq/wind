
CREATE procedure [dbo].[P_미환수마스터_사원]
	@본부코드   varchar(10)='',
    @미환수일자	varchar(10)='',
	@사원코드	varchar(10)='',
	@전일금액	int=0,
	@환수금액	int=0,
	@당일금액	int=0, 
	@등록자		varchar(10)='',
	@비고		varchar(200)
as
begin
    set @본부코드 = case when isnull(@본부코드,'') in('','null','00000') then '' else @본부코드 end

    if @본부코드 = ''
    begin
        raiserror('설정된 본부코드가 없어 저장할 수 없습니다.', 16, 1, '', '', '')
        return
    end

    update 미환수마스터 
        set 전일금액   = @전일금액,
	        환수금액   = @환수금액,
		    당일금액   = @당일금액,
	        비고   = @비고,
	   	    등록자 = @등록자
    where 미환수일자 = @미환수일자
        and 사원코드 = @사원코드

    if @@ROWCOUNT = 0	  
        insert 미환수마스터
            (본부코드, 미환수일자,  사원코드,  전일금액, 환수금액, 당일금액, 비고, 등록자)
        values(@본부코드, @미환수일자, @사원코드, @전일금액, @환수금액, @당일금액, @비고, @등록자)

end


