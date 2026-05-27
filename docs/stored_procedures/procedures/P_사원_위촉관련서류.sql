/*
 사원 위촉서류 관리

 2019.03.07 IC,Kim

 P_사원_위촉관련서류 's','002010','1'
 select * from 사원_위촉관련서류
 P_사원_위촉관련서류 'i','000493','102','1','admin'
*/
CREATE proc [dbo].[P_사원_위촉관련서류]
@구분            varchar(1) = 's',
@사원코드        varchar(10)= '',
@서류구분        varchar(1) = '',
@위촉서류코드    varchar(3) = '',
@제출여부        varchar(1) = '',
@등록사원코드    varchar(10)= ''
as
 set nocount on;

 if @구분 = 's' 
	 select @사원코드 사원코드, a.CD_CODE 위촉서류코드, a.nm_code 위촉서류명, isnull(b.제출여부,'0') 제출여부, STR_RELATION1 서류구분
	  from sy_hrcode a  
	   left outer join 사원_위촉관련서류 b on a.CD_CODE = b.위촉서류코드 and b.사원코드 = @사원코드
	 where  a.CL_CODE = 'HU45'
	   and a.yn_use = 'T'
	   and STR_RELATION1 = @서류구분
	   and a.CD_CODE <> '*'
	   order by NO_SORT

 if @구분 = 'i' and exists(select 'x' from 사원_위촉관련서류 where 사원코드 = @사원코드 and 위촉서류코드 = @위촉서류코드)
    set @구분 = 'u'
  
 if @구분 = 'i' 

     insert into 사원_위촉관련서류(사원코드, 위촉서류코드, 제출여부 , 등록사원코드 )
	 select @사원코드 , @위촉서류코드, @제출여부 , @등록사원코드   
 
 if @구분 = 'u'
    
	  update a
		set 제출여부 = @제출여부 
	   from 사원_위촉관련서류 a
	   where 사원코드 = @사원코드 
		 and 위촉서류코드 = @위촉서류코드

 -- 공통코드처럼 가져오기...
 if @구분 = 'c'   
	 select '' 사원코드, a.CD_CODE 위촉서류코드, a.nm_code 위촉서류명, 0 제출여부, STR_RELATION1 서류구분
	  from sy_hrcode a   
	 where  a.CL_CODE = 'HU45'
	   and a.yn_use = 'T'
	   and a.CD_CODE <> '*'
	   and a.STR_RELATION1 =  @사원코드  -- 1,2
	   order by NO_SORT

/*


create table 사원_위촉관련서류(
 사원코드         varchar(10) not null,
 위촉서류코드     varchar(3) not null,              -- hu45
 제출여부         varchar(1) not null default '0',  -- 0,1 : 체크박스.
 
 등록사원코드     varchar(10) not NULL default 'admin',
 등록일자         datetime  not NULL default getdate(),
 수정사원코드     varchar (10) NULL,
 수정일자         datetime  NULL,
 primary key(사원코드, 위촉서류코드)
)

*/