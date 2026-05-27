/*
 사업단별 마감처리...
 --select *from 마감마스터 a 
*/

 CREATE proc [dbo].[P_마감마스터]
	@작업구분			varchar(1) = 'i'
	,@마감년월			varchar(6) = ''
	,@본부코드			varchar(10) = ''
	,@계약마감			varchar(1) = ''
	,@예외처리마감		varchar(1) = ''
	,@수입수수료오픈일	varchar(8) = ''
	,@급여조직오픈일	varchar(8) = ''
	,@급여개인오픈일	varchar(8) = ''
	,@비고				varchar(200) = ''
	,@작업자			varchar(20) = ''
 as
 begin
	
	set nocount on;

	if len(@급여조직오픈일) < 8
		select @급여조직오픈일 = NULL
	if len(@급여개인오픈일) < 8
		select @급여개인오픈일 = NULL
	if len(@수입수수료오픈일) < 8
		select @수입수수료오픈일 = NULL

	if @작업구분 = 'i'
	begin
		update	a
		set		계약마감 = @계약마감
				, 예외처리마감 = @예외처리마감
				, 수입수수료오픈일 = @수입수수료오픈일
				, 급여조직오픈일 = @급여조직오픈일
				, 급여개인오픈일 = @급여개인오픈일
				, 비고 = @비고
				, 작업자 = @작업자
		from	마감마스터 a
		where	마감년월 = @마감년월
		and		본부코드 = @본부코드

		if @@ROWCOUNT = 0
		begin
			 insert into 마감마스터(마감년월,본부코드,계약마감,예외처리마감,수입수수료오픈일,급여조직오픈일,급여개인오픈일,비고,작업자)
			 select @마감년월,@본부코드,@계약마감,@예외처리마감,@수입수수료오픈일,@급여조직오픈일,@급여개인오픈일,@비고,@작업자
		end
	end

	if @작업구분 = 'd'
	begin
		delete	a
		from	마감마스터 a
		where	마감년월 = @마감년월
		and		본부코드 = @본부코드
	end
end