CREATE OR REPLACE FUNCTION public.sp_generate_packs(p_pack_lot_id integer)
  RETURNS TABLE(total_packs integer, total_cards integer)
  LANGUAGE plpgsql                                       
 AS $function$                                           
 DECLARE                                                 
     v_figurita_lot_id INT;                              
     v_tenant_id INT;                                    
     v_album_id INT;                                     
     v_cards_per_pack INT;                               
                                                         
     v_total_cards INT;                                  
     v_total_packs INT;                                  
                                                         
     rec RECORD;                                         
     v_pack_id INT;                                      
 BEGIN                                                   
                                                         
     -- 1. Pack lot                                      
     SELECT figurita_lot_id, tenant_id                   
     INTO v_figurita_lot_id, v_tenant_id                 
     FROM pack_lots                                      
     WHERE id = p_pack_lot_id;                           
                                                         
     IF v_figurita_lot_id IS NULL THEN                   
         RAISE EXCEPTION 'Pack lot not found';           
     END IF;                                             
                                                         
     -- 2. Contexto álbum                                
     SELECT album_id                                     
     INTO v_album_id                                     
     FROM figurita_lots                                  
     WHERE id = v_figurita_lot_id;                       
                                                         
     -- 3. cards_per_pack                                
     SELECT cards_per_pack                               
     INTO v_cards_per_pack                               
     FROM pack_settings                                  
     WHERE tenant_id = v_tenant_id                       
       AND album_id = v_album_id;                        
                                                         
     IF v_cards_per_pack IS NULL THEN                    
         RAISE EXCEPTION 'Pack settings not found';      
     END IF;                                             
                                                         
     -- 4. Total cards                                   
     SELECT COUNT(*)                                     
     INTO v_total_cards                                  
     FROM lot_cards                                      
     WHERE figurita_lot_id = v_figurita_lot_id;          
                                                         
     -- 5. Validación estricta                           
     IF v_total_cards % v_cards_per_pack <> 0 THEN       
         RAISE EXCEPTION 'Cards not divisible into packs';
     END IF;                                              
                                                          
     v_total_packs := v_total_cards / v_cards_per_pack;   
                                                          
     -- 6. Validación anti doble ejecución                
     IF EXISTS (                                          
         SELECT 1 FROM packs WHERE pack_lot_id = p_pack_lot_id
     ) THEN                                         
         RAISE EXCEPTION 'Packs already generated'; 
     END IF;                                        
                                                    
     -- 7. Cursor de lot_cards                      
     FOR rec IN                                     
         SELECT *                                   
         FROM lot_cards                             
         WHERE figurita_lot_id = v_figurita_lot_id  
         ORDER BY id                                
     LOOP                                           
                                                    
         -- Crear pack cada N cards                 
         IF NOT FOUND OR (v_total_cards % v_cards_per_pack = 0) THEN
             NULL;                                  
         END IF;                                    
                                                    
     END LOOP;                                      
                                                    
     -- 🔥 MEJOR APPROACH: set-based (más limpio)    
                                                    
     -- 8. Crear packs                              
     INSERT INTO packs (tenant_id, pack_lot_id)     
     SELECT v_tenant_id, p_pack_lot_id              
     FROM generate_series(1, v_total_packs);        
                                                    
     -- 9. Asignar pack_cards                       
     INSERT INTO pack_cards (pack_id, lot_card_id)  
     SELECT                                         
         p.id,                                      
         lc.id                                      
     FROM (                                         
         SELECT id,                                 
                ROW_NUMBER() OVER (ORDER BY id) AS rn
         FROM lot_cards                             
         WHERE figurita_lot_id = v_figurita_lot_id  
     ) lc                                           
     JOIN (                                         
         SELECT id,                                 
                ROW_NUMBER() OVER (ORDER BY id) AS pack_rn 
         FROM packs                                         
         WHERE pack_lot_id = p_pack_lot_id                   
     ) p                                                     
     ON CEIL(lc.rn::numeric / v_cards_per_pack) = p.pack_rn; 
                                                      
     -- 10. Update pack_lots                          
     UPDATE pack_lots                                 
     SET total_packs_generated = v_total_packs,       
         available_packs = v_total_packs              
     WHERE id = p_pack_lot_id;                        
                                                      
     RETURN QUERY                                     
     SELECT v_total_packs, v_total_cards;             
                                                      
 END;                                                 
 $function$                                           
 