
   /*
    -- 기타거래내용등록관리
	-- 2018.04.18
	-- IC,Kim
   */

 --  P_시재표_기타거래내역 'd','3'
  -- select * from 시재표_기타거래내역

 create proc [dbo].[P_시재표_기타거래내역]
    @구분               varchar(1)  = 's',
    @일련번호           bigint = 0,
    @결재년월           varchar(6)  ='',
    @점포코드           varchar(10) ='',   -- 사업단레벨만 등록.... 
	@사용일자           varchar(10) = '',  
    @계정과목           varchar(10) ='', 
	@거래처명           varchar(100) = '',
    @사용금액           numeric(13) =0,	 
    @적요               varchar(200)='',
    @카드번호           varchar(20) ='', 
    @등록사원코드       varchar(10) =''
  as
     set nocount on;
	
	 declare @MSG varchar(100);
	 
	 set @사용일자 = replace(replace(replace(@사용일자,'/',''),'.',''),'-','')
	 
	
    -- 본사마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@결재년월 and 시재구분='기타' and 점포코드 = @점포코드 and 본사마감 = 'T')
		begin
			select @MSG = '[' + @결재년월 +  '] 해당월의 [본사] 기타 시재작업이 마감되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
     -- 점포마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@결재년월  and 시재구분='기타' and 점포코드 = @점포코드 and 점포마감 = 'T')
		begin
			select @MSG = '[' + @결재년월 +  '] 해당월의 [사업단] 기타 시재작업이 마감되었습니다. 먼저 마감해제 하세요 !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
		
		 
	  if @구분 = 'i' and exists(select 'x' from 시재표_기타거래내역 where 일련번호 = @일련번호 ) 
		 set @구분 = 'u'

	  if (@구분 = 'i') begin

	      insert into 시재표_기타거래내역( 
			  결재년월
			, 점포코드
			, 사용일자
			, 계정과목
			, 거래처명
			, 사용금액
			, 적요
			, 카드번호
			, 등록사원코드
			, 등록일자
			, 수정사원코드
			, 수정일자
		  )
		   
		  select 
		          @결재년월
				, @점포코드
				, @사용일자
				, @계정과목
				, @거래처명
				, @사용금액
				, @적요
				, @카드번호
				, @등록사원코드
		        , getdate()
				, @등록사원코드
				, getdate()

	  end

	  if (@구분 ='u') begin

	      update a
		    set
			  결재년월 = @결재년월
			, 점포코드 = @점포코드
			, 사용일자 = @사용일자
			, 계정과목 = @계정과목
			, 거래처명 = @거래처명
			, 사용금액 = @사용금액
			, 적요     = @적요
			, 카드번호 = @카드번호 
			, 수정사원코드 = @등록사원코드
			, 수정일자     =   getdate()
         from 시재표_기타거래내역 a
	    where 일련번호 = @일련번호

	  end

	   if (@구분 ='d') begin
	      delete  시재표_기타거래내역 where 일련번호 = @일련번호 -- convert(bigint,@일련번호)
	   end 