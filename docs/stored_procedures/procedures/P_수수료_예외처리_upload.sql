
 -- select * from pay_수수료_예외처리
 -- exec P_수수료_예외처리_upload

-- 신전산 megaNet 이관완료, 2020-02-04
CREATE proc [dbo].[P_수수료_예외처리_upload]
  @작업구분      char(1) = 'i',
  @업적년월      varchar(10)='',

  @수금사원      varchar(20)='',
  @예외구분      varchar(10)='',  -- 구분
  @일련번호      numeric(18,0)=0,
  
  @증권번호      varchar(50)='',
  @제휴사명      varchar(30)='',   
  @예외처리      varchar(50)='',  
  @시책          varchar(50)='',
  @지급액        numeric(18,0)=0,
  @수수료여부    char(1) = '',
  @비고          varchar(200)='',
  @등록자        varchar(20)=''    
as
 -- 사원코드로 조직정보 찾기..
 declare 
   @본부코드  varchar(15),
   @지사코드  varchar(15),
   @지점코드  varchar(15),
   @팀코드    varchar(15),
   @보험사코드  varchar(15),
   @지급항목    varchar(50),
   @구분        varchar(20)

 select @본부코드 = isnull(사업단,''),@지사코드 = isnull(본부,''), @지점코드=isnull(지점,''),@팀코드 = isnull(센터,'')
   from 사원마스터v where 사원코드 = @수금사원 

 -- 1.보험사코드 구하기.
 select @보험사코드 = cd_code from SY_HRCODE (nolock) where nm_code = @제휴사명 and cl_code = 'IS01'
 -- 2.예외처리 / 시책 분리 해서 넣기.

 if(@예외처리 <> '') begin
    set @구분     = '예외처리' 
	set @지급항목 = @예외처리
 end
 if(@시책 <> '') begin
    set @구분     = '시책' 
	set @지급항목 = @시책
 end
 
 if @수수료여부 = '' 
    set @수수료여부 = 'N'
	 
 insert into Pay_수수료_예외처리(업적년월,수금사원,예외구분,제휴사코드,증권번호,본부코드,지사코드,지점코드,팀코드,지급구분,수수료명,지급액,수수료여부,비고,등록자)
 select @업적년월,@수금사원,@예외구분,@보험사코드,@증권번호,@본부코드,@지사코드,@지점코드,@팀코드,@구분,@지급항목,@지급액,@수수료여부,@비고,@등록자 

 if @작업구분 = 'd'
     delete Pay_수수료_예외처리
	  where 업적년월 = @업적년월   
 
