


-- exec P_제휴사_기초자료프로시저생성 'P_Pay_동양생명_기초자료'   
CREATE procedure [dbo].[P_제휴사_기초자료프로시저생성_백업_20191226]
	@프로시저명	varchar(100)=''
as

declare @본문 varchar(max), @파라메터 varchar(2000), @테이블명 varchar(100), @필드명 varchar(1000)

set @테이블명 = replace(@프로시저명,'P_','')

if exists (select 'x' from sysobjects where name = @프로시저명)
   set @본문 = 'alter procedure  '+@프로시저명+'   '+ '@gbn char(1)='''','
else    
   set @본문 = 'create procedure '+@프로시저명+'   '+ '@gbn char(1)='''','
 
-- 프로시져의 파라메터 리스트 
DECLARE AA CURSOR FOR 
/*
select '@'+convert(varchar(50),a.name)+'     '+ 
       case convert(varchar(10), a.user_type_id) when '167' then 'varchar('+convert(varchar(3),a.max_length)+')' 
                                                 when '61'  then 'DATETIME'
                                                 when '108' then 'numeric(18)' end +',' */
select '@'+convert(varchar(50),a.name)+'     '+ 
       case convert(varchar(10), a.user_type_id) when '167' then 'varchar('+convert(varchar(3),a.max_length)+')=''''' 
												 when '56'  then 'varchar('+convert(varchar(3),a.precision)+')=0'
												 when '62'  then 'varchar('+convert(varchar(3),a.precision)+')=0' 
                                                 when '108' then 'varchar('+convert(varchar(3),a.precision)+')=0' end +' ,'
  from sys.columns a, sysobjects b
 where a.object_id = b.id
   and b.name = @테이블명
	      
OPEN AA;
	     		  
FETCH AA INTO  @파라메터;
	     
while @@fetch_status <> -1
begin

   select @본문 = @본문 + @파라메터;
   FETCH AA INTO  @파라메터;
	     
end
	     
CLOSE AA;
deallocate AA;  	   
   
select @본문 = left(@본문, LEN(@본문)-1)
   
select @본문 = @본문 +' as '+
                      ' if @gbn=''d'' delete from '+@테이블명+' where 마감일자 = @마감일자 and 구분 = @구분 '+
                      ' else begin'+
                      ' delete from '+@테이블명+' where 마감일자 = @마감일자 and 구분 = @구분 '+
                      ' insert '+@테이블명+'('

-- 테이블의 필드명
DECLARE BB CURSOR FOR 
select '['+a.name+'],'
  from sys.columns a, sysobjects b
 where a.object_id = b.id
   and b.name = @테이블명   
	      
OPEN BB;
	     		  
FETCH BB INTO  @필드명;
	     
while @@fetch_status <> -1
begin

   select @본문 = @본문 + @필드명;
   FETCH BB INTO  @필드명;
	     
end
	     
CLOSE BB;
deallocate BB;  	   

select @본문 = left(@본문, LEN(@본문)-1)+') Values ('
   
-- 인서트문장의 values 에 매칭되는 파라메터   
DECLARE CC CURSOR FOR 

select    -- int,numeric 일때, ',' 제거..
       case when a.user_type_id in (108,56) then (
                        ' case when replace(@'+convert(varchar(50),a.name) +','','','''') = '''' then 0 else convert(numeric(18,7),replace(@'+convert(varchar(50),a.name) +','','','''')) end,'
                       )
            when a.user_type_id in (62) then (
                        ' case when replace(@'+convert(varchar(50),a.name) +','','','''') = '''' then 0 else convert(float,replace(@'+convert(varchar(50),a.name) +','','','''')) end,'
                       )
            else '@'+convert(varchar(50),a.name)+','
            end            
  from sys.columns a, sysobjects b
 where a.object_id = b.id
   and b.name = @테이블명
	      
OPEN CC;
	     		  
FETCH CC INTO  @파라메터;
	     
while @@fetch_status <> -1
begin

   select @본문 = @본문 + @파라메터;
   FETCH CC INTO  @파라메터;
	     
end
	     
CLOSE CC;
deallocate CC;  	   
   
select @본문 = left(@본문, LEN(@본문)-1)+') end'

  -- print @본문
   
  exec(@본문)



