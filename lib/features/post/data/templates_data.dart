import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';
import '../models/template_model.dart';

const List<TemplateModel> availableTemplates = [
  TemplateModel(
    id: '1', name: 'Daily Vlog', captionPlaceholder: 'My day in 60 seconds...', hashtags: '#vlog #daily #setrise', color: Color(0xFF4CC9F0),
  ),
  TemplateModel(
    id: '2', name: 'Challenge', captionPlaceholder: 'Can you do this? 🤔', hashtags: '#challenge #trending', color: Color(0xFFFF4D6D),
  ),
  TemplateModel(
    id: '3', name: 'Review', captionPlaceholder: 'Honest review of...', hashtags: '#review #product', color: Color(0xFFF4B400),
  ),
  TemplateModel(
    id: '4', name: 'Tutorial', captionPlaceholder: 'How to... Step by step', hashtags: '#tutorial #learn', color: Color(0xFF2ECC71),
  ),
  TemplateModel(
    id: '5', name: 'Meme', captionPlaceholder: 'When you... 😂', hashtags: '#meme #funny', color: Color(0xFF4CC9F0),
  ),
];
