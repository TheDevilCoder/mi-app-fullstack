 CREATE OR REPLACE FUNCTION public.sp_generate_lot_cards(p_figurita_lot_id integer)
   RETURNS TABLE(total_cards integer, possible_packs integer)   
   LANGUAGE plpgsql                                             
  AS $function$                                                 
  DECLARE                                                       
      v_album_id INT;                                           
      v_tenant_id INT;                                          
      v_cards_per_pack INT;                                     
                                                                
      v_total_cards INT := 0;                                   
      v_possible_packs INT := 0;                                
                                                                
      rec RECORD;                                               
  BEGIN                                                         
                                                                
      -- 1. Lote                                                
      SELECT album_id, tenant_id                                
      INTO v_album_id, v_tenant_id                              
      FROM figurita_lots                                        
      WHERE id = p_figurita_lot_id;                             
                                                                
      IF v_album_id IS NULL THEN                                
          RAISE EXCEPTION 'Lot not found';                      
      END IF;                                                   
                                                                
      -- 2. Config                                              
      SELECT cards_per_pack                                     
      INTO v_cards_per_pack                                     
      FROM pack_settings                                        
      WHERE tenant_id = v_tenant_id                             
        AND album_id = v_album_id;                              
                                                                
      IF v_cards_per_pack IS NULL THEN                          
          RAISE EXCEPTION 'Pack settings not found';            
      END IF;                                                   
                                                                
      -- 3. Ya generado?                                        
      IF EXISTS (                                               
          SELECT 1 FROM lot_cards                               
          WHERE figurita_lot_id = p_figurita_lot_id             
      ) THEN                                                    
          RAISE EXCEPTION 'Lot already generated';              
      END IF;                                                   
                                                                
      ---------------------------------------------------       
      -- 4. SIMULACIÓN (NO INSERTA NADA)                        
      ---------------------------------------------------       
      FOR rec IN                                                
          SELECT *                                              
          FROM figurita_lot_generation_rules                    
          WHERE figurita_lot_id = p_figurita_lot_id             
      LOOP                                                      
                                                                
          SELECT v_total_cards + COUNT(*)                       
          INTO v_total_cards                                    
          FROM figuritas f                                      
          WHERE f.album_id = v_album_id                         
            AND f.card_number::INT BETWEEN rec.from_card_number::INT AND rec.to_card_number::INT
            AND f.is_active = true;                            
                                                               
      END LOOP;                                                
                                                               
      -- 5. VALIDACIÓN ESTRICTA                                
      IF v_total_cards = 0 THEN                                
          RAISE EXCEPTION 'No cards generated from rules';     
      END IF;                                                  
                                                               
      IF v_total_cards % v_cards_per_pack <> 0 THEN            
          RAISE EXCEPTION 'Total cards (%) must be multiple of cards_per_pack (%)',
              v_total_cards, v_cards_per_pack;                
      END IF;                                                 
                                                              
      ---------------------------------------------------     
      -- 6. INSERT REAL                                       
      ---------------------------------------------------     
      FOR rec IN                                              
          SELECT *                                            
          FROM figurita_lot_generation_rules                  
          WHERE figurita_lot_id = p_figurita_lot_id           
      LOOP                                                    
                                                              
          INSERT INTO lot_cards (figurita_lot_id, figurita_id)
          SELECT                                              
              p_figurita_lot_id,                              
              f.id                                            
          FROM figuritas f                                    
          WHERE f.album_id = v_album_id                       
            AND f.card_number::INT BETWEEN rec.from_card_number::INT AND rec.to_card_number::INT
            AND f.is_active = true;                               
                                                                  
      END LOOP;                                                   
                                                                  
      -- 7. UPDATE LOTE                                           
      UPDATE figurita_lots                                        
      SET total_cards = v_total_cards                             
      WHERE id = p_figurita_lot_id;                               
                                                                  
      -- 8. RETURN                                                
      v_possible_packs := v_total_cards / v_cards_per_pack;       
                                                                  
      RETURN QUERY                                                
      SELECT v_total_cards, v_possible_packs;                     
                                                                  
  END;                                                            
  $function$                                                      
  
