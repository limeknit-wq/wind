
/*

9.수정사항
   1. 지급액/ 공제액 항목이 공백이 입력될 수 있으므로..  파라미터(구.numeric -> 신.varchar) 타입 변경
      -.2018.04.30 백성흠 수정

-- select * from pay_수수료_예외처리2 where 마감일자 ='20150131' 
-- exec P_수수료_예외처리_upload2 'i','0','20180530','지급','M611652','Y','','M213800','25050',' ','Y','N','N','기타지급(세전)','시책금-메리츠화재 6106212520','Y','N','N','6106212520','메리츠화재' 
*/

-- -- 신전산 megaNet 이관완료, 2020-02-04
CREATE proc [dbo].[P_수수료_예외처리_upload2](
	@작업구분			varchar(4)		= 'i'
	, @일련번호			numeric(18, 0)	= 0

	, @업적년월			varchar(10)		= ''
	, @예외처리구분		varchar(20)		= '' -- 수수료, 시책
	, @등록사원코드		varchar(20)		= ''
	, @엑셀등록여부		varchar(1)		= '' -- 엑셀:Y / 수기:N : 엑셀로 올린것은 다시올릴때, 삭제하고 다시올라감.

	, @지사장코드		varchar(20)		= ''
	, @수금사원			varchar(20)		= ''

	, @지급액			varchar(30)	    = ''   --, @지급액			numeric(18, 0)	= 0  -.2018.04.30 백성흠 수정
	, @공제액			varchar(30)	    = ''   --, @공제액			numeric(18, 0)	= 0  -.2018.04.30 백성흠 수정
		
	, @과표여부			varchar(1)		= ''
	, @기지급공제여부	varchar(1)		= ''
	, @원천세공제여부	varchar(1)		= ''
	, @지급_공제항목	varchar(100)	= ''
	, @비고				varchar(300)	= ''
	, @해당사원직접반영	varchar(1)		= ''
	, @분담금반영여부	varchar(1)		= ''
	, @시책여부			varchar(1)		= ''
	, @증권번호			varchar(50)		= ''
	, @보험사코드	    varchar(15) = ''
    , @보험사명			varchar(50)		= ''
)
as

	SET NOCOUNT ON;
	
	declare 
		@본부코드		varchar(15)
		, @지사코드		varchar(15)
		, @지점코드		varchar(15)
		, @팀코드		varchar(15)
		, @지급항목		varchar(50)
		, @구분			varchar(20)
		, @n지급액      numeric(18,0) = 0
		, @n공제액      numeric(18,0) = 0
		, @수금사원본부	varchar(15)
		, @등록사원권한	varchar(15)
		, @MSG			varchar(200)

	--엑셀자료 공백이면 통과
    if (@작업구분 = 'i' AND  LTRIM(RTRIM(@예외처리구분)) = '') return

	-- 사원코드로 조직정보 찾기..
	select	  @지사코드	= isnull(본부, '')
			, @지점코드	= isnull(지점, '')
			, @팀코드	= isnull(센터, '')
	from	사원마스터v  (nolock)
	where	사원코드 = ltrim(rtrim(@수금사원))

	-- 2020.02.25 손혜진 수정, 본부코드는 등록사원 기준!! (조직 이동 문제 때문)
	select	@본부코드	= isnull(사업단, '')
	,		@등록사원권한 = isnull(조직권한코드,'')
	from	사원마스터v (nolock)
	where	사원코드 = @등록사원코드

	if (@작업구분 = 'i' and @수금사원 = '')
	begin
		Raiserror(' 수금사원코드가 없어서 등록 할수가  없습니다...',16, 1, '', '', '')
		return -1
	end
	
	-- 2023-06-30 수금사원 사업단과 비교
	select	@수금사원본부	= isnull(사업단, '')
	from	사원마스터v (nolock)
	where	사원코드		= @수금사원

	if (@수금사원본부 <> @본부코드 AND @등록사원권한 != '00')
	begin
		SET @MSG = '인사마감월 기준 같은 사업단 소속 데이터만 업로드 가능합니다.
(오류사원코드 : ' + @수금사원 + ')
삭제 후 재업로드 바랍니다.';
		Raiserror(@MSG,16, 1, '', '', '')
		return -1
	end


BEGIN TRY 

    -- 파라미터 변경 작업
	IF isnull(@지급액,'') = ''	 SET @n지급액 = 0	ELSE SET @n지급액 = CONVERT(numeric(18,0), @지급액);
	IF isnull(@공제액,'') = ''	 SET @n공제액 = 0	ELSE SET @n공제액 = CONVERT(numeric(18,0), @공제액);

	if @작업구분 = 'i' and @수금사원 <> ''
	begin
		-- 1.보험사코드 구하기.
		if @엑셀등록여부 = 'Y' and isnull(@보험사명,'') <> ''
		begin
            select @보험사코드 = cd_code from sy_hrcode (nolock) where nm_code like @보험사명 + '%' and cl_code = 'IS01'
		end
     
		if @일련번호 <> 0
		begin
			update	a
			set		등록사원코드 = @등록사원코드
					, 지사장코드 = @지사장코드
					, 수금사원 = @수금사원
					, 예외처리구분 = @예외처리구분
					, 지급액 = isnull(@n지급액,0)
					, 공제액 = isnull(@n공제액,0)
					, 과표여부 = @과표여부
					, 기지급공제여부 = @기지급공제여부
					, 원천세공제여부 = @원천세공제여부
					, 지급_공제항목 = ISNULL(@지급_공제항목,'')
					, 비고 = ISNULL(@비고,'')
					, 해당사원직접반영 = @해당사원직접반영
					, 분담금반영여부 = @분담금반영여부
					, 시책여부 = @시책여부
					, 증권번호 = @증권번호
					, 보험사코드 = @보험사코드
					, 본부코드 = @본부코드
					, 지사코드 = @지사코드
					, 지점코드 = @지점코드
					, 팀코드   = @팀코드
					, 수정일자 = getdate()
			from	Pay_수수료_예외처리2 a
			where	일련번호 = @일련번호
			and		업적년월 = @업적년월
		end

		if @@ROWCOUNT = 0
		begin
			-- 2.예외처리 / 시책 분리 해서 넣기. 
			if @수금사원 <> ''
				insert into Pay_수수료_예외처리2(
						업적년월, 예외처리구분, 등록사원코드, 엑셀등록여부, 지사장코드, 수금사원, 지급액, 공제액, 과표여부, 기지급공제여부
						, 원천세공제여부, 지급_공제항목, 비고, 해당사원직접반영, 분담금반영여부, 시책여부, 증권번호, 보험사코드, 보험사명, 본부코드, 지사코드, 지점코드, 팀코드,등록일자, 수정일자)
				select	@업적년월, @예외처리구분, @등록사원코드, @엑셀등록여부, @지사장코드, ltrim(rtrim(@수금사원)), isnull(@n지급액,0), isnull(@n공제액,0), @과표여부, @기지급공제여부
						, @원천세공제여부, ISNULL(@지급_공제항목,''), ISNULL(@비고,''), @해당사원직접반영, @분담금반영여부, @시책여부, @증권번호, @보험사코드, @보험사명, @본부코드, @지사코드, @지점코드, @팀코드,getdate(), getdate()
		end
	end

	if @작업구분 = 'd'
	begin
		delete	a
		from	Pay_수수료_예외처리2 a
		where	일련번호 = @일련번호
	end

    if @작업구분 = 'd'
	begin
		delete	a
		from	Pay_수수료_예외처리2 a
		where	일련번호 = @일련번호
	end

    if @작업구분 = 'ad'
	begin
		delete	a
		from	Pay_수수료_예외처리2 a
		where	업적년월 = @업적년월
        and     본부코드 = @본부코드
        and     등록사원코드 = @등록사원코드
	end

END TRY

BEGIN CATCH  
  DECLARE @ErrorMessage	AS  VARCHAR(500);  
  SET @ErrorMessage = ERROR_MESSAGE() +' [증권번호 : '+@증권번호+']' +' [수금사원 : '+@수금사원+']' +' [지급_공제항목 : '+@지급_공제항목+']' +' [비고 : '+@비고+']';  
  RAISERROR(@ErrorMessage,16,-1);    
  RETURN
END CATCH 