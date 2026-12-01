import 'package:flutter/material.dart';
import 'package:creator_studio/core/theme/aurora.dart';
import '../models/template_model.dart';

const List<TemplateModel> availableTemplates = [
  TemplateModel(
    id: '1', name: 'Daily Vlog', captionPlaceholder: 'My day in 60 seconds...', hashtags: '#vlog #daily #setrise', color: AuroraColors.dark.secondary,
  ),
  TemplateModel(
    id: '2', name: 'Challenge', captionPlaceholder: 'Can you do this? 🤔', hashtags: '#challenge #trending', color: AuroraColors.dark.like,
  ),
  TemplateModel(
    id: '3', name: 'Review', captionPlaceholder: 'Honest review of...', hashtags: '#review #product', color: AuroraColors.dark.warning,
  ),
  TemplateModel(
    id: '4', name: 'Tutorial', captionPlaceholder: 'How to... Step by step', hashtags: '#tutorial #learn', color: AuroraColors.dark.success,
  ),
  TemplateModel(
    id: '5', name: 'Meme', captionPlaceholder: 'When you... 😂', hashtags: '#meme #funny', color: AuroraColors.dark.secondary,
  ),
];
