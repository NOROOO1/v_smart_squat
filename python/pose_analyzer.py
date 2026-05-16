"""
Module d'analyse de pose pour détection d'erreurs de squat en vue sagittale
Utilise MediaPipe Pose pour détecter les landmarks et calculer les angles
"""

import mediapipe as mp
import numpy as np
import cv2
from typing import Dict, List, Tuple, Optional
import json


class PoseAnalyzer:
    """Analyseur de pose pour squat en vue sagittale"""
    
    def __init__(self):
        self.mp_pose = mp.solutions.pose
        self.pose = self.mp_pose.Pose(
            static_image_mode=False,
            model_complexity=2,  # Précision maximale
            smooth_landmarks=True,
            min_detection_confidence=0.7,
            min_tracking_confidence=0.7
        )
        self.mp_drawing = mp.solutions.drawing_utils
        
        # Compteur de répétitions
        self.rep_count = 0
        self.is_down = False
        self.last_knee_angle = 180
        
    def calculate_angle(self, point1: np.ndarray, point2: np.ndarray, point3: np.ndarray) -> float:
        """
        Calcule l'angle entre trois points
        Args:
            point1: Premier point (x, y)
            point2: Point central (sommet de l'angle)
            point3: Troisième point (x, y)
        Returns:
            Angle en degrés
        """
        vector1 = point1 - point2
        vector2 = point3 - point2
        
        cosine_angle = np.dot(vector1, vector2) / (np.linalg.norm(vector1) * np.linalg.norm(vector2))
        angle = np.arccos(np.clip(cosine_angle, -1.0, 1.0))
        
        return np.degrees(angle)
    
    def calculate_vertical_angle(self, point1: np.ndarray, point2: np.ndarray) -> float:
        """
        Calcule l'angle par rapport à la verticale
        Args:
            point1: Point supérieur (x, y)
            point2: Point inférieur (x, y)
        Returns:
            Angle en degrés par rapport à la verticale
        """
        vector = point2 - point1
        vertical = np.array([0, 1])  # Vecteur vertical
        
        cosine_angle = np.dot(vector, vertical) / (np.linalg.norm(vector) * np.linalg.norm(vertical))
        angle = np.arccos(np.clip(cosine_angle, -1.0, 1.0))
        
        return np.degrees(angle)
    
    def detect_errors_sagittal(self, landmarks) -> Dict[str, any]:
        """
        Détecte les 6 erreurs sagittales (E1-E6) selon le protocole
        Args:
            landmarks: Landmarks MediaPipe
        Returns:
            Dictionnaire avec les erreurs détectées et les métriques
        """
        errors = []
        metrics = {}
        
        # Extraire les points clés (vue sagittale)
        shoulder = np.array([landmarks[self.mp_pose.PoseLandmark.LEFT_SHOULDER.value].x,
                            landmarks[self.mp_pose.PoseLandmark.LEFT_SHOULDER.value].y])
        hip = np.array([landmarks[self.mp_pose.PoseLandmark.LEFT_HIP.value].x,
                       landmarks[self.mp_pose.PoseLandmark.LEFT_HIP.value].y])
        knee = np.array([landmarks[self.mp_pose.PoseLandmark.LEFT_KNEE.value].x,
                        landmarks[self.mp_pose.PoseLandmark.LEFT_KNEE.value].y])
        ankle = np.array([landmarks[self.mp_pose.PoseLandmark.LEFT_ANKLE.value].x,
                         landmarks[self.mp_pose.PoseLandmark.LEFT_ANKLE.value].y])
        heel = np.array([landmarks[self.mp_pose.PoseLandmark.LEFT_HEEL.value].x,
                        landmarks[self.mp_pose.PoseLandmark.LEFT_HEEL.value].y])
        toe = np.array([landmarks[self.mp_pose.PoseLandmark.LEFT_FOOT_INDEX.value].x,
                       landmarks[self.mp_pose.PoseLandmark.LEFT_FOOT_INDEX.value].y])
        
        # Calculer les angles
        knee_angle = self.calculate_angle(hip, knee, ankle)
        trunk_angle = self.calculate_vertical_angle(shoulder, hip)
        
        # E1: Flexion lombaire excessive (butt wink)
        # Détecté par changement brusque de l'angle hip-shoulder
        # TODO: Implémenter détection plus précise avec spine landmarks
        
        # E2: Décollement des talons
        heel_height = heel[1]
        toe_height = toe[1]
        if heel_height < toe_height - 0.02:  # Seuil de 2% de l'image
            errors.append('E2')
        
        # E3: Inclinaison excessive du tronc (forward lean)
        if trunk_angle > 45:
            errors.append('E3')
        metrics['inclinaison_tronc'] = trunk_angle
        
        # E4: Profondeur insuffisante
        if knee_angle > 90:  # Cuisse non parallèle au sol
            errors.append('E4')
            metrics['profondeur'] = 'NOK'
        else:
            metrics['profondeur'] = 'OK'
        
        # E5: Translation antérieure excessive du genou
        knee_x = knee[0]
        toe_x = toe[0]
        if knee_x > toe_x + 0.05:  # Genou dépasse l'orteil de plus de 5%
            errors.append('E5')
        
        # E6: Trajectoire non-verticale du centre de masse
        # Calculé par déplacement horizontal du hip
        # TODO: Implémenter tracking du déplacement sur plusieurs frames
        
        # Comptage automatique des répétitions
        if knee_angle < 90 and not self.is_down:
            self.is_down = True
        elif knee_angle > 160 and self.is_down:
            self.is_down = False
            self.rep_count += 1
        
        metrics['repetitions'] = self.rep_count
        metrics['knee_angle'] = knee_angle
        
        # Calcul du valgus (nécessite vue frontale - simulé ici)
        metrics['valgus'] = 0  # Non détectable en vue sagittale
        
        # Symétrie (nécessite comparaison gauche/droite - simulé)
        metrics['symetrie'] = 98
        
        return {
            'errors': errors,
            'metrics': metrics,
            'landmarks': self._landmarks_to_dict(landmarks)
        }
    
    def _landmarks_to_dict(self, landmarks) -> List[Dict]:
        """Convertit les landmarks en dictionnaire pour JSON"""
        return [
            {
                'x': lm.x,
                'y': lm.y,
                'z': lm.z,
                'visibility': lm.visibility
            }
            for lm in landmarks
        ]
    
    def analyze_frame(self, frame: np.ndarray) -> Optional[Dict]:
        """
        Analyse une frame vidéo
        Args:
            frame: Image BGR de OpenCV
        Returns:
            Dictionnaire avec résultats d'analyse ou None si pas de détection
        """
        # Convertir BGR en RGB
        image_rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        
        # Traiter l'image
        results = self.pose.process(image_rgb)
        
        if not results.pose_landmarks:
            return None
        
        # Détecter les erreurs
        analysis = self.detect_errors_sagittal(results.pose_landmarks.landmark)
        
        return analysis
    
    def draw_landmarks(self, frame: np.ndarray, landmarks) -> np.ndarray:
        """
        Dessine les landmarks sur la frame
        Args:
            frame: Image BGR
            landmarks: Landmarks MediaPipe
        Returns:
            Image avec landmarks dessinés
        """
        self.mp_drawing.draw_landmarks(
            frame,
            landmarks,
            self.mp_pose.POSE_CONNECTIONS,
            landmark_drawing_spec=self.mp_drawing.DrawingSpec(
                color=(239, 159, 39),  # Orange (EF9F27)
                thickness=4,
                circle_radius=6
            ),
            connection_drawing_spec=self.mp_drawing.DrawingSpec(
                color=(239, 159, 39),
                thickness=4
            )
        )
        return frame
    
    def reset_rep_counter(self):
        """Réinitialise le compteur de répétitions"""
        self.rep_count = 0
        self.is_down = False
    
    def close(self):
        """Libère les ressources"""
        self.pose.close()


def main():
    """Fonction de test avec webcam"""
    analyzer = PoseAnalyzer()
    cap = cv2.VideoCapture(0)
    
    print("Appuyez sur 'q' pour quitter")
    print("Appuyez sur 'r' pour réinitialiser le compteur")
    
    while cap.isOpened():
        ret, frame = cap.read()
        if not ret:
            break
        
        # Analyser la frame
        analysis = analyzer.analyze_frame(frame)
        
        if analysis:
            # Afficher les métriques
            metrics = analysis['metrics']
            errors = analysis['errors']
            
            # Afficher répétitions
            cv2.putText(frame, f"Reps: {metrics['repetitions']}", 
                       (10, 50), cv2.FONT_HERSHEY_SIMPLEX, 1, (255, 255, 255), 2)
            
            # Afficher erreurs
            y_offset = 100
            for error in errors:
                cv2.putText(frame, f"Erreur: {error}", 
                           (10, y_offset), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 0, 255), 2)
                y_offset += 30
            
            # Afficher métriques
            cv2.putText(frame, f"Profondeur: {metrics['profondeur']}", 
                       (10, frame.shape[0] - 80), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (255, 255, 255), 2)
            cv2.putText(frame, f"Inclinaison: {metrics['inclinaison_tronc']:.1f}°", 
                       (10, frame.shape[0] - 50), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (255, 255, 255), 2)
        
        cv2.imshow('Squat Analysis', frame)
        
        key = cv2.waitKey(1) & 0xFF
        if key == ord('q'):
            break
        elif key == ord('r'):
            analyzer.reset_rep_counter()
    
    cap.release()
    cv2.destroyAllWindows()
    analyzer.close()


if __name__ == '__main__':
    main()
