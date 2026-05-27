 
   /*
    -- 은행거래내용등록관리
	-- 2018.03.26
	-- IC,Kim
   */

 --  P_시재표_은행거래내역 'd','3'

  CREATE proc [dbo].[P_시재표_은행거래내역]
    @구분               varchar(1)  = 's',
    @일련번호           bigint = 0,
    @시재년월           varchar(6)  ='',
    @점포코드           varchar(10) ='',   -- 사업단레벨만 등록....  
    @통장코드           varchar(10) ='',
    @계정과목           varchar(10) ='',
    @거래일시           varchar(30) ='', -- 년월일 시분초
    @출금액             numeric(13) =0,
    @입금액             numeric(13) =0,
    @잔액               numeric(13) =0,
    @의뢰인             varchar(100)='',
    @상대계좌번호       varchar(50) ='',
    @상대은행           varchar(30) ='',
    @거래구분           varchar(50) ='',
    @내용               varchar(200)='',
    @증빙               varchar(10) ='',  -- 9999 (기타) 이면 입력가능,  시재표_은행거래내역_증빙기타
    @거래처명           varchar(100)='',
    @등록사원코드       varchar(10) ='',
	@파일명         varchar(100) = '',
	@파일URL            varchar(300) = ''
  as
     set nocount on;
	
	 declare @MSG varchar(100);
	
	set @시재년월 = replace(@시재년월,'-','');
	set @시재년월 = replace(@시재년월,'.','');
	set @시재년월 = replace(@시재년월,'/','');
	set @거래일시 = RTRIM(LTRIM(@거래일시));

	
    -- 본사마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@시재년월 and 시재구분='통장' and 점포코드 = @점포코드 and 본사마감 = 'T')
		begin
			select @MSG = '[' + @시재년월 +  '] 해당월의 [본사] 시재표작업이 마감되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
     -- 점포마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@시재년월  and 시재구분='통장' and 점포코드 = @점포코드 and 점포마감 = 'T')
		begin
			select @MSG = '[' + @시재년월 +  '] 해당월의 [사업단] 시재표작업이 마감되었습니다. 먼저 마감해제 하세요 !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
		
		 
	  if @구분 = 'i' and exists(select 'x' from 시재표_은행거래내역 where 일련번호 = @일련번호 ) 
		 set @구분 = 'u'

	  if (@구분 = 'i') begin
	      
		   -- 시재년월 체크
			 if len(@시재년월) <> 6
			 begin
				   select @MSG = '[' + @시재년월 +  '] ==> 년월타입이 맞지 않습니다. !! ';
					RAISERROR(@MSG, 16, -1)
					RETURN
			 end

	      insert into 시재표_은행거래내역(시재년월, 점포코드, 통장코드, 계정과목, 거래일시, 출금액, 입금액, 잔액, 의뢰인,
		                                  상대계좌번호, 상대은행, 거래구분, 내용, 증빙, 거래처명, 파일명, 파일URL, 등록사원코드,등록일자, 수정사원코드,수정일자)
		  select @시재년월, @점포코드, @통장코드, @계정과목, @거래일시, @출금액, @입금액, @잔액, @의뢰인,
		         @상대계좌번호, @상대은행, @거래구분, @내용, @증빙, @거래처명, @파일명, @파일URL, @등록사원코드,getdate(), @등록사원코드,getdate()

	  end

	  if (@구분 ='u') begin 

	      update a
		    set
			  시재년월 = @시재년월
			, 점포코드 = @점포코드
			, 통장코드 = @통장코드
			, 계정과목 = @계정과목
			, 거래일시 = @거래일시
			, 출금액   = @출금액
			, 입금액   = @입금액
			, 잔액     = @잔액
			, 의뢰인   = @의뢰인
			, 상대계좌번호 = @상대계좌번호
			, 상대은행 = @상대은행
			, 거래구분 = @거래구분
			, 내용     = @내용
			, 증빙     = @증빙
			, 거래처명 = @거래처명 
			, 파일명 = @파일명
			, 파일URL    = @파일URL
			, 수정사원코드 = @등록사원코드
			, 수정일자 = getdate()
         from 시재표_은행거래내역 a
	    where 일련번호 = @일련번호

	  end

	   if (@구분 ='d') begin
	      delete  시재표_은행거래내역 where 일련번호 = @일련번호 -- convert(bigint,@일련번호)
	   end 