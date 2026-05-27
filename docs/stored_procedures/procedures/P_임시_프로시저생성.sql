
-- P_프로시저생성 'P_RAW_메트라이프_증번별'   
CREATE procedure [dbo].[P_임시_프로시저생성]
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
                      ' if @gbn=''d'' delete from '+@테이블명+' where 마감일자 = @마감일자 '+
                      ' else insert '+@테이블명+'('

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

/*
select    -- int,numeric 일때, ',' 제거..
       case when a.user_type_id in (108,56,62) then (
                        ' case when replace(@'+convert(varchar(50),a.name) +','','','''') = '''' then 0 else convert(numeric(18,0),replace(@'+convert(varchar(50),a.name) +','','','''')) end,'
                       )
            else '@'+convert(varchar(50),a.name)+','
            end            
  from sys.columns a, sysobjects b
 where a.object_id = b.id
   and b.name = @테이블명
*/
SELECT    -- int,numeric 일때, ',' 제거..
       (
        CASE WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') AND A.NUMERIC_SCALE = 0 THEN (
                    ' CASE WHEN REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''') = '''' THEN 0 ELSE ROUND(replace(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','',''''),0,1) END,'  --소수점이 없는 경우에는 절사
                   )
             WHEN a.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') AND A.NUMERIC_SCALE <> 0 THEN (
                    ' CASE WHEN REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''') = '''' THEN 0 ELSE CONVERT(numeric('+CONVERT(VARCHAR(10), A.NUMERIC_PRECISION)+','+CONVERT(VARCHAR(10), A.NUMERIC_SCALE)+'),REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''')) END,'
                   )    
             WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar') 
			      AND (COLUMN_NAME like '%일자' OR COLUMN_NAME like '%년월' OR COLUMN_NAME IN ('개시일','경과일','계약일','기준일','납입일','소멸일','승낙일','영수일','위촉일','이체일','입금일','지급일','처리일','청약일')) THEN	(
				  'REPLACE(REPLACE(REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+',''-'',''''),''/'',''''),''.'',''''),'
				  )					           
	         ELSE '@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+','
        END
	   )				         
  FROM INFORMATION_SCHEMA.COLUMNS A
 WHERE A.TABLE_NAME = @테이블명
       
OPEN CC;
	     		  
FETCH CC INTO  @파라메터;
	     
while @@fetch_status <> -1
begin

   select @본문 = @본문 + @파라메터;
   FETCH CC INTO  @파라메터;
	     
end
	     
CLOSE CC;
deallocate CC;  	   
   
select @본문 = left(@본문, LEN(@본문)-1)+')'

 -- print @본문
   
  exec(@본문)


