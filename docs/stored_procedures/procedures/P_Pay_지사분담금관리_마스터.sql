

 /*
    지사분담금 기본 마스터 관리...
	IC,Kim
	2017.09.08
 */
 /*
  -- 지사레벨에만 분담금 부과됨....
  update a set 분담금대상여부='T' from 점포마스터 a
    where 점포분류 = '04' 
      and 직상점포코드   in ('0000000008') -- csLife 는 일단 제외. 


 drop table Pay_지사분담금관리_마스터
 create table Pay_지사분담금관리_마스터(
   지사코드        varchar(10) not null,
   분담금대상여부  varchar(1)  not null,  -- T/F
   반영유형        varchar(1)  not null,  --A,B,C
   생보분담율      varchar(3) default 0,
   손보분담율      varchar(3) default 0,
   자동차분담율    varchar(3) default 0,
   일반분담율      varchar(3) default 0,
   구지사분담율    varchar(3) default 0,
   비고            varchar(300) null,
   등록사원코드    varchar(10) default 'ADMIN',
   등록일자        datetime default getdate(),
   수정사원코드    varchar(10) default 'ADMIN',
   수정일자        datetime default getdate(),
   primary key( 지사코드)
 )
  
truncate table Pay_지사분담금관리_마스터

-- 1. 신규등록
insert into Pay_지사분담금관리_마스터(지사코드, 분담금대상여부,반영유형)
  select  a.점포코드 , a.분담금대상여부, 'B'   -- 정산월초 자동계산. 
	  from  F_ORG_TopDown_과거시점조직연동('0000000001','201708') a  
      where a.분담금대상여부 ='T' 
	   and not exists(select 1 from Pay_지사분담금관리_마스터 where 지사코드 = a.점포코드 )


-- 2. 정보수정   
     update a set 분담금대상여부 = b.분담금대상여부
	   from Pay_지사분담금관리_마스터 a
	   inner join 점포마스터 b on a.지사코드 = b.점포코드 


  -- 마스터 조회..
  select b.본부명,b.점포명,a.* from Pay_지사분담금관리_마스터 a
     inner join 점포마스터v b on a.지사코드 = b.점포코드 
  order by 순서3
  */
 
 -- P_Pay_지사분담금관리_마스터 's',''

 CREATE proc [dbo].[P_Pay_지사분담금관리_마스터]

 @구분             varchar(1)  = '', 
 @분담금대상여부   varchar(1)    = '',  
 @조직코드         varchar(10) = '' ,
 @반영유형s        varchar(3) = '',
 ---- 리스트데이터
 @점포코드         varchar(10) = '', 
 @반영유형         varchar(3)='',
 @생보분담율       varchar(3) = '0', 
 @손보분담율       varchar(3) = '0', 
 @자동차분담율     varchar(3) ='0', 
 @일반분담율       varchar(3) = '0', 
 @구지사분담율     varchar(3) = '0', 

 @사원코드       varchar(10) = '',
 @비고             varchar(300)  = '',

 @등록사원코드     varchar(10) = ''  

 as
   set nocount on;

  set @분담금대상여부 = isnull(@분담금대상여부,'')
  if isnull(@조직코드,'') = '' set @조직코드 = '0000000001'

 -- 1.지사분담금 생성...
   if @구분 = 'i' begin
    
	if exists(select 1 from Pay_지사분담금관리_마스터 where 점포코드 = @점포코드)
	 BEGIN
   		 Raiserror('   해당지사는, 이미 등록된 분담율 정보가 있습니다..',16, -1, '', '', '')
		 RETURN
	END
    else
		 insert into Pay_지사분담금관리_마스터(점포코드, 분담금대상여부, 반영유형,생보분담율, 손보분담율, 자동차분담율, 일반분담율, 구지사분담율, 등록사원코드,수정사원코드)
		 select  @점포코드 , @분담금대상여부 ,'B' ,@생보분담율, @손보분담율, @자동차분담율, @일반분담율, @구지사분담율,@등록사원코드,@등록사원코드 
		  
  end
 -- 2. 누락건 생성...
  if @구분 = 'C' begin
    
    insert into Pay_지사분담금관리_마스터(점포코드, 분담금대상여부, 반영유형, 등록사원코드,수정사원코드)
    select  a.점포코드 as 지사코드 , a.분담금대상여부 ,'B' 반영유형 ,@등록사원코드,@등록사원코드 
	  from  점포마스터 a  
      where a.분담금대상여부 ='T' 
	    and not exists(select 1 from Pay_지사분담금관리_마스터 where 점포코드 = a.점포코드 )
		  
  end

  if @구분 = 'u' begin
   
     update a
	    set  
		    분담금대상여부 = @분담금대상여부, 
			반영유형       = @반영유형, 
			생보분담율     = @생보분담율, 
			손보분담율     = @손보분담율, 
			자동차분담율   = @자동차분담율, 
			일반분담율     = @일반분담율, 
			구지사분담율   = @구지사분담율, 
			사원코드       = @사원코드,
			비고           = @비고
	   from Pay_지사분담금관리_마스터 a
	  where 점포코드 = @점포코드
	
	  -- 점포정보의 분담금대상여부도 같이 변경
	   update a 
	      set 분담금대상여부 = @분담금대상여부
	     from 점포마스터 a
	    where 점포코드 = @점포코드   
	   
  end

  if @구분 = 's' begin
  -- 2.조회
         
		-- 신규로 들어온 분담금 대상자 체크해서 넣기..  
		insert into Pay_지사분담금관리_마스터(점포코드, 분담금대상여부, 반영유형, 등록사원코드,수정사원코드)
		select  a.점포코드 as 지사코드 , a.분담금대상여부 ,'B' 반영유형 ,@등록사원코드,@등록사원코드 
		  from  점포마스터 a  
		  where a.분담금대상여부 ='T' 
			and not exists(select 1 from Pay_지사분담금관리_마스터 where 점포코드 = a.점포코드 )
		  

		  select b.본부명,b.점포명 지사명,a.*, hu.사원명
		    from Pay_지사분담금관리_마스터 a
			 inner join 점포마스터v b on a.점포코드 = b.점포코드  
			 inner join  F_ORG_TopDown(@조직코드) c on a.점포코드 = c.점포코드
			 left outer join 사원마스터 hu on a.사원코드 = hu.사원코드
		   where a.분담금대상여부 like @분담금대상여부+'%'
		     and a.반영유형 like isnull(@반영유형s,'') +'%'
		  order by b.순서3
        

   end


  if @구분 = 'd' begin

      delete Pay_지사분담금관리_마스터 where 점포코드 = @점포코드 

  end 
   
