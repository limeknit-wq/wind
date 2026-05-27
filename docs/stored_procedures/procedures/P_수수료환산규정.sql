
-- 신전산 MegaNet 반영 완료

CREATE proc [dbo].[P_수수료환산규정]
 @구분        char(1) = 'i', 
 @SEQ         int     =0,
 @본부        varchar(10) = '',
 @지사        varchar(10) = '',
 @지점        varchar(10) = '',
 @보험사코드  varchar(20) = '',
 @보험사구분  varchar(10) = '',
 @상품구분    varchar(10) = '',
 @납입시작    int = 0,
 @납입종료    int = 0,
 @납입주기    varchar(10) = '',
 @상품코드    varchar(20) = '',
 @상품명      varchar(100) = '',
 @지급기준    varchar(10) = '',
 @시작일자    varchar(8) = '',
 @종료일자    varchar(8) = '',
 @조정율      numeric(13,3) = 0,
 @종료구분    char(1) = '',
 @등록자      varchar(15) = ''
 as

 SET NOCOUNT ON;

 if @구분 = 'i'    
    begin

	SET @상품코드 = ISNULL(@상품코드,'');
	SET @상품명 = ISNULL(@상품명,'');

	if isnull(@보험사코드,'') <> ''
	begin
		SELECT	@보험사구분 = CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END
		FROM	SY_HRCODE A
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE = @보험사코드
	end

	 update a 
	    set 본부      =	 @본부       , 
			지사      =	 @지사       , 
			지점      =	 @지점       , 
			보험사코드=	 @보험사코드 , 
			보험사구분=	 @보험사구분 , 
			상품구분  =	 @상품구분   ,
			납입시작  =  @납입시작,
			납입종료  =  @납입종료, 
			납입주기  =	 @납입주기   , 
			상품코드  =	 @상품코드   , 
			상품명    =	 @상품명     , 
			지급기준  =	 @지급기준   , 
			시작일자  =	 @시작일자   , 
			종료일자  =	 @종료일자   , 
			조정율    =	 @조정율     , 
			종료구분  =  @종료구분   ,
			등록자    =	 @등록자      
       from 수수료환산규정 a
      where SEQ = @SEQ
     
      if @@ROWCOUNT = 0 
	     insert into 수수료환산규정(본부,지사,지점,보험사코드,보험사구분,상품구분,납입시작,납입종료,납입주기,상품코드,상품명,지급기준,시작일자,종료일자,조정율,종료구분,등록자)
	        values(@본부,@지사,@지점,@보험사코드,@보험사구분,@상품구분,@납입시작,@납입종료,@납입주기,@상품코드,@상품명,@지급기준,@시작일자,@종료일자,@조정율,@종료구분,@등록자)
    end

 if @구분 = 'd'
    delete 	수수료환산규정 where SEQ = @SEQ	
