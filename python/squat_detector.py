"""
Détecteur de squat avancé avec analyse d'angles et comptage de répétitions
Basé sur MediaPipe Pose - Vue Sagittale
Inspiré de : https://github.com/Pradnya1208/Squats-angle-detection-using-OpenCV-and-mediapipe_v1
"""

import cv2
import mediapipe as mp
import numpy as np
from typing import Dict, List, Tuple, Optional
import json


class SquatDetector:
    """Détecteur de squat avec analyse biomécanique complète"""
    
    def __init__(self):
        # Initialiser MediaPipe Pose
        self.mp_pose = mp.solutions.pose
        self.mp_drawing = mp.solutions.drawing_utils
        self.pose = self.mp_pose.Pose(
            static_image_mode=False,
            model_complexity=2,
            smooth_landmarks=True,
            min_detection_confidence=0.7,
            min_tracking_confidence=0.7
        )
        
        # Compteur de répétitions
        self.counter = 0
        self.stage = "up"  # "up" ou "down"
        
        # Historique pour filtre de Kalman simplifié
        self.angle_history = []
        self.max_history = 5
        
        # Seuils d'angles
        self.SQUAT_THRESHOLD_DOWN = 90  # Angle genou pour descente
        self.SQUAT_THRESHOLD_UP = 160   # Angle genou pour montée
        self.TRUNK_ANGLE_MAX = 45       # Angle tronc max acceptable
        
    def calculate_angle(self, a: List[float], b: List[float], c: List[float]) -> float:
        """
        Calcule l'angle entre trois points
        Args:
            a, b, c: Points [x, y] où b est le sommet
        Returns:
            Angle en degrés
        """
        a = np.array(a)
        b = np.array(b)
        c = np.array(c)
        
        radians = np.arctan2(c[1] - b[1], c[0] - b[0]) - \
                  np.arctan2(a[1] - b[1], a[0] - b[0])
        angle = np.abs(radians * 180.0 / np.pi)
        
        if angle > 180.0:
            angle = 360 - angle
            
        return angle
    
    def calculate_vertical_angle(self, point_top: List[float], point_bottom: List[float]) -> float:
        """
        Calcule l'angle par rapport à la verticale
        Args:
            point_top: Point supérieur [x, y]
            point_bottom: Point inférieur [x, y]
        Returns:
            Angle en degrés par rapport à la verticale
        """
        dx = point_bottom[0] - point_top[0]
        dy = point_bottom[1] - point_top[1]
        
        angle = np.abs(np.arctan2(dx, dy) * 180.0 / np.pi)
        return angle
    
    def smooth_angle(self, angle: float) -> float:
        """
        Lisse l'angle avec moyenne mobile (filtre simple)
        Args:
            angle: Angle brut
        Returns:
            Angle lissé
        """
        self.angle_history.append(angle)
        if len(self.angle_history) > self.max_history:
            self.angle_history.pop(0)
        
        return np.mean(self.angle_history)
    
    def detect_squat_phase(self, knee_angle: float) -> Tuple[int, str]:
        """
        Détecte la phase du squat et compte les répétitions
        Args:
            knee_angle: Angle du genou
        Returns:
            (compteur, phase)
        """
        if knee_angle > self.SQUAT_THRESHOLD_UP:
            self.stage = "up"
        
        if knee_angle < self.SQUAT_THRESHOLD_DOWN and self.stage == "up":
            self.stage = "down"
            self.counter += 1
        
        return self.counter, self.stage
    
    def calculate_position_score(self, landmarks) -> float:
        """
        Calcule le score de positionnement pour calibration (0-100%)
        Args:
            landmarks: Landmarks MediaPipe
        Returns:
            Score de 0 à 100
        """
        score = 0.0
        
        # Vérifier visibilité des landmarks clés
        key_landmarks = [
            self.mp_pose.PoseLandmark.LEFT_SHOULDER,
            self.mp_pose.PoseLandmark.LEFT_HIP,
            self.mp_pose.PoseLandmark.LEFT_KNEE,
            self.mp_pose.PoseLandmark.LEFT_ANKLE,
        ]
        
        visible_count = 0
        for lm in key_landmarks:
            if landmarks[lm.value].visibility > 0.7:
                visible_count += 1
        
        # Score basé sur visibilité (40 points max)
        score += (visible_count / len(key_landmarks)) * 40
        
        # Score basé sur position centrée (30 points max)
        hip = landmarks[self.mp_pose.PoseLandmark.LEFT_HIP.value]
        if 0.3 < hip.x < 0.7:  # Centré horizontalement
            score += 30
        
        # Score basé sur taille dans le cadre (30 points max)
        shoulder = landmarks[self.mp_pose.PoseLandmark.LEFT_SHOULDER.value]
        ankle = landmarks[self.mp_pose.PoseLandmark.LEFT_ANKLE.value]
        body_height = abs(shoulder.y - ankle.y)
        
        if 0.5 < body_height < 0.8:  # Taille optimale dans le cadre
            score += 30
        
        return min(score, 100.0)
    
    def analyze_squat(self, landmarks, image_width: int, image_height: int) -> Dict:
        """
        Analyse complète du squat
        Args:
            landmarks: Landmarks MediaPipe
            image_width: Largeur de l'image
            image_height: Hauteur de l'image
        Returns:
            Dictionnaire avec toutes les métriques
        """
        # Extraire les coordonnées des landmarks (vue sagittale - côté gauche)
        shoulder = [
            landmarks[self.mp_pose.PoseLandmark.LEFT_SHOULDER.value].x * image_width,
            landmarks[self.mp_pose.PoseLandmark.LEFT_SHOULDER.value].y * image_height
        ]
        hip = [
            landmarks[self.mp_pose.PoseLandmark.LEFT_HIP.value].x * image_width,
            landmarks[self.mp_pose.PoseLandmark.LEFT_HIP.value].y * image_height
        ]
        knee = [
            landmarks[self.mp_pose.PoseLandmark.LEFT_KNEE.value].x * image_width,
            landmarks[self.mp_pose.PoseLandmark.LEFT_KNEE.value].y * image_height
        ]
        ankle = [
            landmarks[self.mp_pose.PoseLandmark.LEFT_ANKLE.value].x * image_width,
            landmarks[self.mp_pose.PoseLandmark.LEFT_ANKLE.value].y * image_height
        ]
        heel = [
            landmarks[self.mp_pose.PoseLandmark.LEFT_HEEL.value].x * image_width,
            landmarks[self.mp_pose.PoseLandmark.LEFT_HEEL.value].y * image_height
        ]
        toe = [
            landmarks[self.mp_pose.PoseLandmark.LEFT_FOOT_INDEX.value].x * image_width,
            landmarks[self.mp_pose.PoseLandmark.LEFT_FOOT_INDEX.value].y * image_height
        ]
        
        # Calculer les angles
        knee_angle = self.calculate_angle(hip, knee, ankle)
        knee_angle_smooth = self.smooth_angle(knee_angle)
        
        hip_angle = self.calculate_angle(shoulder, hip, knee)
        trunk_angle = self.calculate_vertical_angle(shoulder, hip)
        
        # Détecter la phase et compter
        reps, stage = self.detect_squat_phase(knee_angle_smooth)
        
        # Détecter les erreurs
        errors = []
        
        # E2: Décollement des talons
        if heel[1] < toe[1] - 5:  # Talon plus haut que orteil
            errors.append('E2')
        
        # E3: Inclinaison excessive du tronc
        if trunk_angle > self.TRUNK_ANGLE_MAX:
            errors.append('E3')
        
        # E4: Profondeur insuffisante
        profondeur = "OK" if knee_angle_smooth < self.SQUAT_THRESHOLD_DOWN else "NOK"
        if profondeur == "NOK" and stage == "down":
            errors.append('E4')
        
        # E5: Genou dépasse l'orteil
        if knee[0] > toe[0] + 20:  # Genou dépasse orteil de plus de 20px
            errors.append('E5')
        
        # Calculer valgus (approximation en vue sagittale)
        # Note: Valgus réel nécessite vue frontale
        valgus_angle = 0.0
        if knee[0] < ankle[0] - 10:  # Genou vers l'intérieur
            valgus_angle = 3.0
        
        # Calculer symétrie (comparaison gauche/droite)
        # En vue sagittale, on compare la stabilité
        symetrie = 98  # Simulé - nécessite vue frontale pour calcul réel
        
        return {
            'repetitions': reps,
            'stage': stage,
            'knee_angle': round(knee_angle_smooth, 1),
            'hip_angle': round(hip_angle, 1),
            'trunk_angle': round(trunk_angle, 1),
            'valgus': round(valgus_angle, 1),
            'profondeur': profondeur,
            'symetrie': symetrie,
            'errors': errors,
            'landmarks': {
                'shoulder': shoulder,
                'hip': hip,
                'knee': knee,
                'ankle': ankle,
                'heel': heel,
                'toe': toe
            }
        }
    
    def draw_landmarks_and_angles(self, image, landmarks, analysis: Dict):
        """
        Dessine les landmarks et les angles sur l'image
        Args:
            image: Image OpenCV
            landmarks: Landmarks MediaPipe
            analysis: Résultats de l'analyse
        Returns:
            Image annotée
        """
        h, w, _ = image.shape
        
        # Dessiner les landmarks MediaPipe
        self.mp_drawing.draw_landmarks(
            image,
            landmarks,
            self.mp_pose.POSE_CONNECTIONS,
            landmark_drawing_spec=self.mp_drawing.DrawingSpec(
                color=(239, 159, 39),  # Orange #EF9F27
                thickness=3,
                circle_radius=5
            ),
            connection_drawing_spec=self.mp_drawing.DrawingSpec(
                color=(239, 159, 39),
                thickness=3
            )
        )
        
        # Afficher les angles sur les articulations
        lm_dict = analysis['landmarks']
        
        # Angle genou
        knee_pos = (int(lm_dict['knee'][0]), int(lm_dict['knee'][1]))
        cv2.putText(image, f"{analysis['knee_angle']:.0f}°", 
                   (knee_pos[0] + 20, knee_pos[1]),
                   cv2.FONT_HERSHEY_SIMPLEX, 0.6, (255, 255, 255), 2)
        
        # Angle hanche
        hip_pos = (int(lm_dict['hip'][0]), int(lm_dict['hip'][1]))
        cv2.putText(image, f"{analysis['hip_angle']:.0f}°", 
                   (hip_pos[0] + 20, hip_pos[1]),
                   cv2.FONT_HERSHEY_SIMPLEX, 0.6, (255, 255, 255), 2)
        
        return image
    
    def process_frame(self, frame: np.ndarray) -> Tuple[np.ndarray, Optional[Dict]]:
        """
        Traite une frame complète
        Args:
            frame: Image BGR OpenCV
        Returns:
            (image annotée, résultats analyse)
        """
        # Convertir en RGB
        image_rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        image_rgb.flags.writeable = False
        
        # Détecter la pose
        results = self.pose.process(image_rgb)
        
        # Reconvertir en BGR pour affichage
        image_rgb.flags.writeable = True
        image = cv2.cvtColor(image_rgb, cv2.COLOR_RGB2BGR)
        
        if not results.pose_landmarks:
            return image, None
        
        # Analyser le squat
        h, w, _ = frame.shape
        analysis = self.analyze_squat(results.pose_landmarks.landmark, w, h)
        
        # Dessiner les landmarks et angles
        image = self.draw_landmarks_and_angles(
            image, 
            results.pose_landmarks, 
            analysis
        )
        
        return image, analysis
    
    def reset_counter(self):
        """Réinitialise le compteur de répétitions"""
        self.counter = 0
        self.stage = "up"
        self.angle_history = []
    
    def close(self):
        """Libère les ressources"""
        self.pose.close()


def main():
    """Test avec webcam"""
    detector = SquatDetector()
    cap = cv2.VideoCapture(0)
    
    print("=== Squat Detector ===")
    print("Appuyez sur 'q' pour quitter")
    print("Appuyez sur 'r' pour réinitialiser le compteur")
    print("Positionnez-vous de PROFIL devant la caméra")
    print()
    
    while cap.isOpened():
        ret, frame = cap.read()
        if not ret:
            break
        
        # Traiter la frame
        annotated_frame, analysis = detector.process_frame(frame)
        
        if analysis:
            # Afficher les métriques en overlay
            h, w, _ = annotated_frame.shape
            
            # Rectangle semi-transparent pour les infos
            overlay = annotated_frame.copy()
            cv2.rectangle(overlay, (10, 10), (300, 200), (0, 0, 0), -1)
            cv2.addWeighted(overlay, 0.6, annotated_frame, 0.4, 0, annotated_frame)
            
            # Répétitions
            cv2.putText(annotated_frame, f"REPS: {analysis['repetitions']}", 
                       (20, 50), cv2.FONT_HERSHEY_SIMPLEX, 1.2, (255, 255, 255), 3)
            
            # Stage
            stage_color = (0, 255, 0) if analysis['stage'] == "up" else (0, 165, 255)
            cv2.putText(annotated_frame, f"Stage: {analysis['stage'].upper()}", 
                       (20, 90), cv2.FONT_HERSHEY_SIMPLEX, 0.7, stage_color, 2)
            
            # Profondeur
            prof_color = (0, 255, 0) if analysis['profondeur'] == "OK" else (0, 0, 255)
            cv2.putText(annotated_frame, f"Profondeur: {analysis['profondeur']}", 
                       (20, 130), cv2.FONT_HERSHEY_SIMPLEX, 0.7, prof_color, 2)
            
            # Inclinaison tronc
            trunk_color = (0, 255, 0) if analysis['trunk_angle'] < 45 else (0, 165, 255)
            cv2.putText(annotated_frame, f"Tronc: {analysis['trunk_angle']:.0f}°", 
                       (20, 170), cv2.FONT_HERSHEY_SIMPLEX, 0.7, trunk_color, 2)
            
            # Erreurs
            if analysis['errors']:
                y_offset = h - 100
                for error in analysis['errors']:
                    cv2.putText(annotated_frame, f"ERREUR: {error}", 
                               (20, y_offset), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 0, 255), 2)
                    y_offset += 35
        
        # Afficher
        cv2.imshow('Squat Analysis - Vue Sagittale', annotated_frame)
        
        # Contrôles
        key = cv2.waitKey(1) & 0xFF
        if key == ord('q'):
            break
        elif key == ord('r'):
            detector.reset_counter()
            print("Compteur réinitialisé")
    
    cap.release()
    cv2.destroyAllWindows()
    detector.close()


if __name__ == '__main__':
    main()
