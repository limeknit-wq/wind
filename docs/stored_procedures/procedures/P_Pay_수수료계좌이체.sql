/*
   수수료 계좌이체 자료 생성 및 조회 
   ic,Kim
   2017.10.20

*/ 
/* 
 -- drop table Pay_수수료계좌이체 
 create table Pay_수수료계좌이체(
    업적년월      varchar(8) not null,
	사원코드      varchar(10) not null,
	본부          varchar(10) null,
	지사          varchar(10) null, 
	지점          varchar(10) null,
	주민번호      varchar(20) null,
	은행코드      varchar(10) null,
	계좌번호      varchar(50) null,
	예금주        varchar(50) null, 
	실지급액      numeric(18,0) default 0,
 	본사보류      varchar(1) null default '0', 
	보류사유      varchar(200) null,

	등록사원코드  varchar(10) not null,
	등록일자      datetime not null default getdate(),
	수정사원코드  varchar(10) not null,
	수정일자      datetime not null default getdate(),
	primary key(업적년월,사원코드)
	)
*/	
 -- P_Pay_수수료계좌이체 'B','201708','','','ADMIN'
 -- P_Pay_수수료계좌이체 'S','201708','0000000001','0','','ADMIN'
 -- P_Pay_수수료계좌이체 'M','201708','0000000001','0','','ADMIN'
 -- select * from Pay_수수료계좌이체

 CREATE proc [dbo].[P_Pay_수수료계좌이체]
   @구분        varchar(1)='S',
   @지급년월    varchar(6)='',
   @점포코드    varchar(10)='',
   @조회구분    varchar(10)='',   -- '' 전체, '1' 보류만, '2' 보류제외 정상건만
   @보류        varchar(1) = '',  --  '1':보류, '0': 정상
   @등록사원코드 varchar(10) = '',
   @사원명      varchar(50)='',
   @직책코드    varchar(50)=''
 as
   set nocount on;
 
  declare @MSG varchar(1000);

  set @조회구분 = isnull(@조회구분,'')
  set @사원명   = isnull(@사원명,'')
  set @직책코드 = isnull(@직책코드,'')

  --if @구분 = 'M'  -- 마감여부 체크
     
--	   select isNULL(송금마감, 'F') AS YN_CLOSE from 마감마스터  where 업적년월 = @지급년월 

  if @구분 = 'B'  -- 수수료 이체 자료생성  -----------------------------------------------------------------------------------------------------

    begin

	 -- select * from Pay_수수료계좌이체
	  /* 
	   if exists( select 1 from 마감마스터  where 업적년월 = @지급년월 and isnull(송금마감,'F') = 'T' ) 
	   begin
	        SET @MSG = '[' + @지급년월 +  '] 년월의 계좌이체작업이 마감 되었습니다. ';

			RAISERROR(@MSG,16,-1)
			RETURN

	   end
	    */

		delete a
		  from Pay_수수료계좌이체 a(nolock)
		  inner join 사원마스터v hu(nolock) on a.사원코드 = hu.사원코드 
		  inner join F_ORG_TopDown(@점포코드) b on hu.직상점포코드 = b.점포코드
		   
		 -- inner join 수수료마감 d on d.업적월 = @업적년월 and  b.지사 = d.점포코드 and isnull(d.송금마감,'N') = 'N' -- 지사별 계좌이체 송금마감 체크...
		 where 지급년월 = @지급년월 
		    
       -- select * from 사원_계좌정보 c where 사원코드 ='170869' and 시작일자 = ( select max(시작일자) from 사원_계좌정보 where 사원코드 = c.사원코드 )


		 insert into Pay_수수료계좌이체(지급년월, 사원코드, 본부, 지사, 지점, 주민번호, 은행코드, 계좌번호, 예금주, 실지급액,등록사원코드,수정사원코드)

		 select 지급년월, a.사원코드, b.본부, b.지사, b.지점, b.주민번호, c.은행코드 ,c.계좌번호 , c.예금주, a.실지급액, @등록사원코드, @등록사원코드
	      from 수수료집계_사원v a 
		    inner join 사원마스터v b on a.사원코드 = b.사원코드  -- and not (b.지점 ='0000000017' and b.퇴직여부 = 'T') -- 직영파트 > 지점채널 지사는 퇴직자는 뺀다...  
		    left outer join 사원_계좌정보 c on a.사원코드 = c.사원코드 and 계좌구분 ='01' and 시작일자 = ( select max(시작일자) from 사원_계좌정보 where 사원코드 = c.사원코드 )
		    --inner join 수수료마감 d on d.업적월 = @업적년월 and  b.지사 = d.점포코드 and isnull(d.본사마감,'N') ='Y' and isnull(d.송금마감,'N') = 'Y' -- 지사별 계좌이체 마감 체크...
			inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = b.직상점포코드 
		  where 지급년월 = @지급년월
		    and a.실지급액 > 0 
			
			 

        -- 보류자 처리
		  update a set 본사보류 = '1'
		   from Pay_수수료계좌이체 a
		  inner join Pay_보류자관리 b on a.사원코드 = b.사원코드 and convert(varchar(8),getdate(),112) between 보류시작일 and 보류종료일 --and b.보류여부 ='T'
		 where 지급년월 = @지급년월
		  --	select * from Pay_보류자관리 

	    
	end

 if @구분 = 'E'  --- 최종 송금파일 생성용...
    
		   select 지급년월, b.본부명, b.지사명, b.지점명,a.사원코드, c.예금주 사원명, a.주민번호,c.은행코드,c.계좌번호,a.실지급액 
		    from Pay_수수료계좌이체 a      
		    inner join 사원마스터v b on a.사원코드 = b.사원코드   
			inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = b.직상점포코드  
			left outer join 사원_계좌정보 c on a.사원코드 = c.사원코드 and 계좌구분 ='01' and c.시작일자 = ( select max(시작일자) from 사원_계좌정보 where 사원코드 = c.사원코드 )
		   where 지급년월 = @지급년월 
		     and 본사보류 <> '1'
            order by e.순서3 , a.예금주



 if @구분 = 'S'
  
  -- FC계좌이체 ( 자동이체 ) 쿼리
  select 지급년월,d.본부명,d.지사명,d.지점명, a.사원코드, b.사원명, b.직책, b.주민번호, c.은행코드 ,c.계좌번호 , c.예금주, a.실지급액, 본사보류
   from Pay_수수료계좌이체 a 
      inner join 사원마스터v b on a.사원코드 = b.사원코드 
	  inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드 	  
	  --left outer join 수수료마감 e on a.지급년월 = e.업적월 and e.점포코드 = a.지사
	  left outer join 사원_계좌정보 c on a.사원코드 = c.사원코드 and 계좌구분 ='01' and c.시작일자 = ( select max(시작일자) from 사원_계좌정보 where 사원코드 = c.사원코드 )
    where 지급년월 =  @지급년월
	  and 본사보류 like isnull(@조회구분,'') +'%'
	  and a.실지급액 > 0
	  and b.사원명 like isnull(@사원명,'')+'%'
	  and b.직책코드 like isnull(@직책코드,'')+'%'
	  order by b.본부명, b.지사명			-- d.순서3, b.사원명 마감관리 화면과 동일하게 조회
	   


 
 if @구분 = 'D' 
  begin

       /*
	   if exists( select 1 from 마감마스터  where 업적년월 = @지급년월 and isnull(송금마감,'F') = 'T' ) 
	   begin
	        SET @MSG = '[' + @지급년월 +  '] 년월의 계좌이체작업이 마감 되었습니다. ';

			RAISERROR(@MSG,16,-1)
			RETURN

	   end
      */

		delete a
		  from Pay_수수료계좌이체 a
		  inner join F_ORG_TopDown(@점포코드) b on a.지사 = b.점포코드 
		  inner join 수수료마감 d on d.업적월 = @지급년월 and  b.지사 = d.점포코드 and isnull(d.송금마감,'N') = 'N' -- 지사별 계좌이체 송금마감 체크...
		 where 지급년월 = @지급년월 

  end	   